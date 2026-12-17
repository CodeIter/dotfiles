#!/usr/bin/env bash

# Print the calendar difference between two date/time strings.
# Usage: diff_dates <start_datetime> <end_datetime>
# The result is always non-negative: if the end precedes the start, the inputs are swapped.
# Example:
# $ diff_dates "2026-01-31 00:00" "2026-03-01 00:00"
# 0 years, 1 months, 0 weeks, 1 days, 0 hours, 0 minutes, 0 seconds
# $ diff_dates "2020-02-29 12:30" "2026-12-12 08:15:30"
# 6 years, 9 months, 1 weeks, 5 days, 19 hours, 45 minutes, 30 seconds
#
diff_dates() {
  if (( $# != 2 )); then
    printf 'Usage: %s <start_datetime> <end_datetime>\n' "${FUNCNAME[0]}" >&2
    return 1
  fi

  local start_ts end_ts
  if ! start_ts=$(date -d "$1" +%s 2>/dev/null); then
    printf 'Error: invalid start date/time: %s\n' "$1" >&2
    return 1
  fi
  if ! end_ts=$(date -d "$2" +%s 2>/dev/null); then
    printf 'Error: invalid end date/time: %s\n' "$2" >&2
    return 1
  fi

  if (( start_ts > end_ts )); then
    local tmp=$start_ts
    start_ts=$end_ts
    end_ts=$tmp
  fi

  # Break both timestamps into calendar fields (%-x suppresses zero padding,
  # so the values are safe for arithmetic and printf)
  local y1 m1 d1 H1 M1 S1 y2 m2 d2 H2 M2 S2
  read -r y1 m1 d1 H1 M1 S1 <<< "$(date -d "@${start_ts}" '+%Y %-m %-d %-H %-M %-S')"
  read -r y2 m2 d2 H2 M2 S2 <<< "$(date -d "@${end_ts}" '+%Y %-m %-d %-H %-M %-S')"

  # Whole months between the two dates; drop one if the end's time within the month
  # has not yet reached the start's time (e.g. Jan 31 -> Mar 1 is 1 month, not 2)
  local start_key=$(( d1 * 86400 + H1 * 3600 + M1 * 60 + S1 ))
  local end_key=$(( d2 * 86400 + H2 * 3600 + M2 * 60 + S2 ))
  local total_months=$(( (y2 * 12 + m2) - (y1 * 12 + m1) ))
  if (( end_key < start_key )); then
    total_months=$(( total_months - 1 ))
  fi

  local years=$(( total_months / 12 ))
  local months=$(( total_months % 12 ))

  # Anchor = start's date and time moved forward by total_months,
  # with the day clamped to the length of the target month
  local anchor_index=$(( y1 * 12 + (m1 - 1) + total_months ))
  local anchor_year=$(( anchor_index / 12 ))
  local anchor_month=$(( anchor_index % 12 + 1 ))

  local days_in_month
  days_in_month=$(date -d "$(printf '%04d-%02d-01 +1 month -1 day' "$anchor_year" "$anchor_month")" +%d) || {
    printf 'Error: could not determine month length\n' >&2
    return 1
  }
  local anchor_day=$(( d1 < days_in_month ? d1 : days_in_month ))

  local anchor_ts
  if ! anchor_ts=$(date -d "$(printf '%04d-%02d-%02d %02d:%02d:%02d' \
      "$anchor_year" "$anchor_month" "$anchor_day" "$H1" "$M1" "$S1")" +%s 2>/dev/null); then
    printf 'Error: anchor date does not exist in the local timezone (DST gap?)\n' >&2
    return 1
  fi

  # Remaining time after the whole months, split into weeks/days/hours/minutes/seconds
  local remaining=$(( end_ts - anchor_ts ))
  local total_days=$(( remaining / 86400 ))
  local weeks=$(( total_days / 7 ))
  local days=$(( total_days % 7 ))
  local hours=$(( (remaining % 86400) / 3600 ))
  local minutes=$(( (remaining % 3600) / 60 ))
  local seconds=$(( remaining % 60 ))

  printf '%d years, %d months, %d weeks, %d days, %d hours, %d minutes, %d seconds\n' \
    "$years" "$months" "$weeks" "$days" "$hours" "$minutes" "$seconds"
}

