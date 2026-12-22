site Quick Notes

title Quick Notes
text You have {length of notes} notes. Click a note to remove it.
row
  input note "Write a note"
  button add "Add"
list notes

keep notes = []

to addNote
  if note is not empty
    add note to notes
    clear note

when add is clicked
  addNote

when note is entered
  addNote

when notes item is clicked
  remove item from notes
