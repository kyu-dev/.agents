# Pixels: . empty · o outline · g body · k screen · h face/glare · w chest · y accents
BODY='oggggggggggggo .oooooooooooo. ..oooooooooo.. .yoggwwwwggoy. .yoggggggggoy. ..oooooooooo.. ...oo....oo... ..yyy....yyy..'

draw_robot() {
  [ -t 1 ] || return 0
  palette=$1; shift
  printf '%s\n' "$@" | awk -v p="$palette" '
    BEGIN { split(p, v, " "); for (i = 1; i <= 6; i++) c[substr("ogkhwy", i, 1)] = v[i] }
    { getline n; s = "\n  "
      for (i = 1; i <= length($0); i++) {
        t = c[substr($0, i, 1)]; u = c[substr(n, i, 1)]
        s = s (t == "" && u == "" ? " " : t == "" ? "\033[38;5;" u "m▄" : u == "" ? "\033[38;5;" t "m▀" : "\033[38;5;" t ";48;5;" u "m▀") "\033[0m"
      }
      printf "%s", s }
    END { print "\n" }'
}

robot_happy() {
  draw_robot "30 115 235 159 230 209" .oooooooooooo. oggggggggggggo ogkkkkkkkkkkgo ogkkhkkkkhkkgo ogkkhkkkkhkkgo \
    ogkkkkkkkkkkgo ogkkkhhhhkkkgo ogkkkkkkkkkkgo $BODY
}

robot_sad() {
  draw_robot "60 146 236 183 225 211" .............. ..y........y.. ...o......o... ....o....o.... .oooooooooooo. \
    oggggggggggggo ogkkkkkkkkkkgo ogkkkkkkhkkkgo ogkkkkkhkkhkgo ogkkkkhkkhkkgo ogkkkhkkhkkkgo ogkkkkkkkkkkgo $BODY
}
