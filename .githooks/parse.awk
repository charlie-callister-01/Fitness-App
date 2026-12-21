# parse.awk: the one rule for a "- key: value" settings line. Reads text on stdin and prints
# "[src<TAB>]key<TAB>value" per setting line, in file order.
#   -v src=<name>   put <name> and a tab in front of every line (optional)
#   -v sect=<name>  only lines under that "## <name>" heading count (optional; default: all lines)
# The key is up to the first colon and is made of letters, digits, _ . -; no space is needed
# after the colon. A value in backticks is taken between the first and last backtick; otherwise
# a trailing "  # comment" is dropped (a value that is only a comment is empty); a template placeholder such as "<unset>" becomes empty.
{ line = $0; sub(/\r$/, "", line) }
sect != "" && line ~ /^## / { insec = (line ~ ("^## " sect "[ \t]*$")); next }
sect != "" && !insec { next }
{
  sub(/^[-*][ \t]+/, "", line)
  if (line !~ /^[A-Za-z0-9_.-]+:/) next
  k = line; sub(/:.*/, "", k)
  v = substr(line, length(k) + 2); sub(/^[ \t]+/, "", v)
  if (substr(v, 1, 1) == "`") { v = substr(v, 2); sub(/`[^`]*$/, "", v) }
  else { sub(/^#.*$/, "", v); sub(/[ \t]+#.*$/, "", v); sub(/[ \t]+$/, "", v) }
  if (v ~ /^<.*>$/) v = ""
  print (src != "" ? src "\t" : "") k "\t" v
}
