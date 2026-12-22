cat out/result.txt 2>/dev/null
for f in out/*.png out/*.jpg; do [ -e "$f" ] && echo "SHOT $(basename "$f") $(base64 < "$f" | tr -d '\n')"; done
true
