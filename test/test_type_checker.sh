#!/bin/bash

normalize() {
  awk '
    /https:\/\/github\.com\/sorbet\/sorbet\/tree\/[0-9a-f]+\/rbi\/[^#]+#L[0-9]+: Defined here/ {
      sub(/tree\/[0-9a-f]+\/rbi\//, "tree/<sha>/rbi/")
      sub(/#L[0-9]+: Defined here$/, "#L<line>: Defined here")
      in_sorbet_rbi = 2
      print
      next
    }
    in_sorbet_rbi == 2 {
      sub(/^[[:space:]]*[0-9]+ \|/, "    <line> |")
      in_sorbet_rbi = 1
      print
      next
    }
    in_sorbet_rbi == 1 {
      sub(/^[[:space:]]+\^/, "             ^")
      in_sorbet_rbi = 0
      print
      next
    }
    /^[[:space:]]*\.\/lib\/typed\/[a-z_]+\.rb:[0-9]+:/ {
      sub(/\.rb:[0-9]+:/, ".rb:<line>:")
      in_lib = 2
      print
      next
    }
    in_lib == 2 {
      match($0, /^[[:space:]]*[0-9]+ \|/)
      prefix_length = RLENGTH
      sub(/^[[:space:]]*[0-9]+ \|/, "    <line> |")
      in_lib = 1
      print
      next
    }
    in_lib == 1 {
      match($0, /^[[:space:]]*\^/)
      column = RLENGTH - 1 - prefix_length
      sub(/^[[:space:]]*\^/, sprintf("%*s^", 12 + column, ""))
      in_lib = 0
      print
      next
    }
    { print }
  '
}

for file in test/test_data/*.rb; do
  filename=$(basename "$file" .rb)
  diff <(bundle exec srb tc --no-error-count --file "$file" 2>&1 | normalize) <(normalize < "test/test_data/$filename.out")
  if [[ $? -ne 0 ]]; then
    fail=1
  fi
done

if [[ $fail == 1 ]]; then
  exit 1
fi
