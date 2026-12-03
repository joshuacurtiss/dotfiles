#
# A function that will send a notification to an ntfy.sh topic. This is useful for sending
# notifications from scripts.
#

function ntfy () {
   local server=${NTFY_SERVER:-https://ntfy.sh}

   # If NTFY_TOPIC is not set, we cannot send a notification.
   if [[ -z $NTFY_TOPIC ]]; then
      echo "${red}ntfy: NTFY_TOPIC is not set or is empty.$norm" >&2
      return 1
   fi

   # If both title and message are not provided, we cannot send a notification.
   if [[ $# -ne 2 ]]; then
      echo "${bold}Usage:$norm ntfy 'title' 'message'" >&2
      return 1
   fi

   local msg_log="$dim($1)$norm $2"
   if curl --fail --show-error --header "Title: $1" --data-raw "$2" "$server/$NTFY_TOPIC" &> /dev/null; then
      echo "${green}${bold}Sent notification:$norm $msg_log" >&2
   else
      echo "${red}${bold}Failed to send notification:$norm $msg_log" >&2
      return 1
   fi
}

function n () {
   if [[ $# -eq 0 ]]; then
      echo "${red}n:$norm Please provide a message to send." >&2
      return 1
   fi
   local host_name=${HOSTNAME:-}
   [[ -z $host_name ]] && host_name=$(hostname)
   host_name=${host_name%.local(|domain)}
   ntfy "${host_name:-ntfy}" "$*"
}
