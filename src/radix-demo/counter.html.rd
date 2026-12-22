site Counter
look light
accent blue

title Counter
heading {count}
row
  button less "-"
  button more "+"
  button reset "Start again"

keep count = 0

when more is clicked
  count += 1

when less is clicked
  count -= 1

when reset is clicked
  count = 0
