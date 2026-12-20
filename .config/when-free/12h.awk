# Convert whenfree output to American date and time notation.
# AWK executes this block once per input line; $0 contains the current line.
{
	# Convert "Mon 21 Dec" to "Mon, Dec 21".
	# Match a weekday, day of the month, and abbreviated month.
	if (match($0, /(Mon|Tue|Wed|Thu|Fri|Sat|Sun) [0-9][0-9]? [A-Z][a-z][a-z]/)) {
		# Extract the matched date and split it into its components.
		date = substr($0, RSTART, RLENGTH)
		split(date, date_parts, " ")
		weekday = date_parts[1]
		day = date_parts[2]
		month = date_parts[3]
		# Reassemble the date in American month-day order.
		converted_date = sprintf("%s, %s %s", weekday, month, day)
		# Replace only the matched portion, preserving surrounding text.
		$0 = substr($0, 1, RSTART - 1) converted_date substr($0, RSTART + RLENGTH)
	}
	# Convert HH:MM times to 12-hour AM/PM notation.
	# match() sets RSTART and RLENGTH (1-based match position and length).
	while (match($0, /[0-2]?[0-9]:[0-5][0-9]/)) {
		# Extract the time and split it into an AWK array (1-indexed).
		time = substr($0, RSTART, RLENGTH)
		split(time, parts, ":")
		# Convert the individual components to 12-hour notation.
		hour = parts[1] + 0
		minute = parts[2]
		am_or_pm = hour < 12 ? "am" : "pm"
		hour = hour % 12 ? hour % 12 : 12
		# sprintf() constructs a string without printing it.
		converted_time = sprintf("%d:%s%s", hour, minute, am_or_pm)
		printf "%s%s", substr($0, 1, RSTART - 1), converted_time
		# Consume processed text so match() finds the next time.
		$0 = substr($0, RSTART + RLENGTH)
	}
	# Print remaining text and terminate the line.
	print $0
}

