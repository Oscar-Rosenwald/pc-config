#!/usr/bin/env nu

# Returns the path to the file where an SSH session is made available by "ssh
# background" and used by "ssh use".
def "control path" [host: string] {
  return $"ControlPath /tmp/($host)"
}

# Returns the path to where the last_used_CC_IP is stored - used by 'get_last_used_CC_IP'.
def CC_spec_path [] { return /tmp/ssh-background-CCs.csv }

# Returns a table of CC specs stored in CC_spec_path.
# Format: table<name: string, IP: string> 
def read_cc_spec [] {
  let file = CC_spec_path

  if not ($file | path exists) {
	error make $"No CC IP stored in ($file). Specify IP manually. Lazy bastard."
  }

  open $file
}

# Writes the argument into CC_spec_path as a CSV.
def store_cc_spec [spec: table<name: string, IP: string>] {
  $spec | to csv | save --force (CC_spec_path)
}

# Returns the last setup/used IP for any of the custom SSH CC commands.
def get_last_used_CC_IP [] {
  read_cc_spec | where name == 'last' | get 0.IP
}

# Stores [ip] in the file returned by 'last_used_CC_path'.
def update_last_used_CC_IP [ip: string] {
  print $"Setting ($ip) as the 'last' used host"
  read_cc_spec
    | update IP {|row| if $row.name == 'last' { $ip } else {} }
    | store_cc_spec $in
}

# Inserts or updates a host by its name and IP to the CC specs.
def add_cc [name: string, ip: string] {
  if not (CC_spec_path | path exists) {
	print $"Creating a new cc spec file with host ($ip) of name ($name)"
	store_cc_spec [[name IP]; [$name $ip] [last $ip]]
  }

  let spec = read_cc_spec

  if ($spec | any name == $name) {
	print $"Updating host ($name) with IP ($ip)"
	$spec
	  | update IP {|row| if $row.name == $name { $ip } else {} }
	  | store_cc_spec $in
  } else {
	print $"Adding new host ($ip) with name ($name)"
    $spec
      | append [[name, IP]; [ $name $ip ]]
      | store_cc_spec $in
  }

  update_last_used_CC_IP $ip
}

# Removes all entries from the CC_spec_path file matching hostIP
# (matchng both IP or name columns). If the result is empty, removes
# the file.
def remove_cc [hostIp: string] {
  print $"Removing host ($hostIp)"

  mut newSpec = read_cc_spec
    | where name != $hostIp and IP != $hostIp

  if ($newSpec | is-empty) {
	print "Removing cc spec file - it's empty now"
	rm (CC_spec_path)
	return
  }

  if not ($newSpec | any name == last) {
	let firstIp = $newSpec | get 0.IP
	print $"Arbitrarily choosing new 'last' IP ($firstIp)"
	$newSpec = $newSpec | append [[name IP]; ['last' $firstIp]]
  }

  store_cc_spec $newSpec
}

# Returns a list<string> of the currently registered CC names
def get_cc_names [] {
  read_cc_spec | where name != last | get name
}

# Converts nameOrIp to an IP.
def name_to_ip [nameOrIp?: string] {
  if ($nameOrIp == null) {
	get_last_used_CC_IP
  } else {
    read_cc_spec
      | where name == $nameOrIp or IP == $nameOrIp
      | get 0.IP
  }
}

# Opens an SSH session in the background and allows other SSH sessions on the
# same host to re-use its authentication so you don't need to type in the
# password all the time.
#
# Use "ssh use" to take advantage of this session. Use "ssh stop" to stop this
# session.
export def "ssh background" [
  hostIp: string,       # IP or address of the target host.
  name?: string,        # Name of the host, default to HOST.
  --user(-u) = "admin", # User on the hostIp.
] {
  let user = $user
  echoc $"--> ssh ($user)@($hostIp) -fMN -o '(control path $hostIp)'"

  (
    ^ssh $"($user)@($hostIp)"     # Open SSH session
    -f                            # Put the session to the background
    -M                            # Open in master mode - other SSH session will use this connections and auth
	-N                            # Allows us not to run any command in master mode, only open the master session
    -o $"(control path $hostIp)"  # Set where this session will be available to other sessions
  )

  let name = if ($name == null) { $hostIp } else { $name }

  add_cc $name $hostIp
}

# Reuse the SSH session opened in the background by calling "ssh background".
export def --wrapped "ssh use" [
  --name(-n): string@get_cc_names, # IP or address of the target host. Defaults to the last used one.
  --user(-u) = "admin",            # User on the host.
  --help,
  ...rest,                         # Command to run + its arguments
] {
  let host = name_to_ip $name
  let controlPath = control path $host
  let user = $user
  let logFile = "/tmp/ssh-use-log"

  if (get_last_used_CC_IP) != $host {
	update_last_used_CC_IP $host
  }

  echoc $"--> ssh ($user)@($host) -o '($controlPath)' -t ($rest | str join ' ') e> ($logFile)"

  if ($rest | any { $in == "logs" }) {
	(
		^ssh $"($user)@($host)"         # Open SSH session
		-o $"($controlPath)"          # Where this session has been made available by "ssh background"
		...$rest                      # Command to run on the session
	) e> $logFile
  } else {
	(
		^ssh $"($user)@($host)"         # Open SSH session
		-o $"($controlPath)"          # Where this session has been made available by "ssh background"
		-t                            # Pass stdin to the remote
		...$rest                      # Command to run on the session
	) e> $logFile
  }
}

# Stop the SSH session created by "ssh background".
export def "ssh stop" [
  name?: string@get_cc_names, # IP or address or name of the target host. Defaults to the last used one.
  --all(-a),                  # Stop the process for all sessions.
] {
  if $all {
	read_cc_spec | do --ignore-errors {
	  each {|row| ssh stop $row.name | ignore --stderr } 
	}

	return
  }

  let host = name_to_ip $name

  (
    ^ssh $host
    -O stop                     # Send the 'stop' command to the SSH session
    -o $"(control path $host)"  # The file where the SSH session was made available by "ssh background"
  ) | ignore --stderr

  remove_cc $host
}