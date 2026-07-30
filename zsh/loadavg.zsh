#
# Terminal graph for recent /proc/loadavg log output
#
# Usage:
#   loadavg_graph [1|5|15] [log_file]
#

loadavg_graph() {
   local average=${1:-1}
   local log_file=${2:-/var/log/loadavg.log}
   local sample_count=${LOADAVG_GRAPH_SAMPLES:-60}
   local field
   local label

   case "$average" in
      1) field=2 ; label='1-minute' ;;
      5) field=3 ; label='5-minute' ;;
      15) field=4 ; label='15-minute' ;;
      *)
         echo "Usage: loadavg_graph [1|5|15] [log_file]" >&2
         return 1
         ;;
   esac

   if [[ ! -r "$log_file" ]]; then
      echo "Log file is not readable: $log_file" >&2
      return 1
   fi

   local graph_output
   graph_output=$(tail -n "$sample_count" "$log_file" | awk -F',' -v field="$field" -v label="$label" '
      function is_number(value) {
         return value ~ /^-?[0-9]+([.][0-9]+)?$/
      }

      BEGIN {
         block_count = split("▁ ▂ ▃ ▄ ▅ ▆ ▇ █", blocks, " ")
         max = 0
         min = -1
         sum = 0
         skipped = 0
      }

      {
         value = $field
         if (NF < field || !is_number(value)) {
            skipped++
            next
         }

         count++
         timestamps[count] = $1
         values[count] = value + 0
         sum += values[count]

         if (min < 0 || values[count] < min) {
            min = values[count]
         }
         if (values[count] > max) {
            max = values[count]
         }
      }

      END {
         if (count == 0) {
            exit 2
         }

         printf "Load average: %s\n", label
         printf "Period: %s to %s (%d entr%s)\n", timestamps[1], timestamps[count], count, (count == 1 ? "y" : "ies")
         printf "Min: %.2f  Avg: %.2f  Max: %.2f  Current: %.2f\n", min, sum / count, max, values[count]
         printf "Graph: "

         if (max == 0) {
            max = 1
         }

         for (i = 1; i <= count; i++) {
            level = int((values[i] / max) * (block_count - 1)) + 1
            if (level < 1) {
               level = 1
            } else if (level > block_count) {
               level = block_count
            }
            printf "%s", blocks[level]
         }

         printf "\n"
         printf "       %s -> %s\n", timestamps[1], timestamps[count]

         if (skipped > 0) {
            printf "Warning: skipped %d malformed entr%s\n", skipped, (skipped == 1 ? "y" : "ies") > "/dev/stderr"
         }
      }
   ')
   local exit_code=$?

   if [[ $exit_code -eq 2 ]]; then
      echo "No valid load average entries found in $log_file" >&2
      return 1
   elif [[ $exit_code -ne 0 ]]; then
      return $exit_code
   fi

   echo "$graph_output"
}
