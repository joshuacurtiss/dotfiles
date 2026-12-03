#!/usr/bin/env zsh

# Asks a one-character multiple-choice question.
#
# Choices are provided as a single string (example: Yneac). Any one-character response
# that appears in the string is accepted, case-insensitively. The uppercase letter marks
# the default answer used when the user presses Enter.
#
# $1: The question to ask
# $2: The list of valid one-char choices; one uppercase char marks the default
# $3: Message shown when input is invalid
#
# Output: prints the sanitized answer (one char, lowercase) to stdout and returns 0.
function choice() {
   local question=$1
   local choices=${2:-Yn}
   local explanation=$3
   local human_choices=''
   local default=''
   local i ch
   local response

   # Validation
   [[ -z $question ]] && echo "Question cannot be empty." >&2 && return 1
   [[ -z $choices ]] && echo "Choices cannot be empty" >&2 && return 2

   # Calculate default choice (capital) and human-readable choices, i.e. "Y/n" for "Yn"
   for ((i=0; i<${#choices}; i++)); do
      ch=${choices:$i:1}
      [[ $ch == [[:upper:]] ]] && default=$ch
      [[ -n $human_choices ]] && human_choices="$human_choices/"
      human_choices="$human_choices$ch"
   done

   # Now clean choices/default to be all lowercase for comparison purposes
   choices=$(printf '%s' "$choices" | tr '[:upper:]' '[:lower:]')
   default=$(printf '%s' "$default" | tr '[:upper:]' '[:lower:]')

   while true; do
      [[ -n $explanation ]] && echo "\n$explanation\n" >&2
      echo -n "$question [$human_choices]: " >&2
      read -r response
      response=${response:-$default}
      response=$(printf '%s' "${response:0:1}" | tr '[:upper:]' '[:lower:]')
      for ((i=0; i<${#choices}; i++)); do
         [[ ${choices:$i:1} == $response ]] && echo "$response" && return 0
      done
   done
}

# Asks a yes/no question and returns 0 for 'yes' and 1 for 'no'. If the user does not
# provide a response, it uses the default value.
function yorn() {
   local question=$1
   local default=${2:-y}
   local choices='yN'
   [[ $default =~ [Yy] ]] && choices='Yn'
   local answer=$(choice "$question" "$choices")
   [[ $answer == y ]] && return 0 || return 1
}

# Asks a question and returns the answer. If the user does not provide a response, it uses
# the default value.
function ask() {
   local question=$1
   local default=$2
   echo -n "$question " >&2
   [[ -n $default ]] && echo -n "[$default] " >&2
   read -r response
   echo "${response:-$default}"
}

# Some formatting helpers
export bold=$(tput bold)
export dim=$(tput dim)
export ul=$(tput smul)
export rmul=$(tput rmul)
export red=$(tput setaf 1)
export green=$(tput setaf 2)
export norm=$(tput sgr0)
