Puzzle Layout
=============

There are 25 safes, each with a unique number. There are 3 "manufacturers", each with its own rules for finding the combination. Each manufacturer represents an increasing level of difficulty. The highest level cannot be solved without outside hints from other safes:

- Level 3: Cannot be figured out without info from other safes. The 3 digits of the code add up to 10, so if you get two digits, you can figure out the third.
- Level 2: Doesn't need info from other safes, but solving without brute force requires listening for clicks, slowing things down. Specifically:
  - Digit 1 is always 4.
  - Before selecting the first digit, you can spin the dial clockwise. There will be a certain number of clicks in a full rotation of the dial. The number of clicks is the second digit.
  - When moving the dial from digit 1 to digit 2, you'll hear some clicks. The number of clicks is the third digit.
- Level 1: Can be opened in a few seconds. The combo is based on the safe number.

The overall hierarchy of the puzzle is as follows:

- THE GOAL SAFE (level 3): opening this completes the run & allows escape.
- THE HINT SAFES (level 3): There are 3 of these. Two of them give you the first/second number in the goal safe's combo, while the third tells you the # of the goal safe. To get into these, the player has to get the combo from one of the level 1/2 safes.
- THE DECOY SAFES (level 3): There should be 1-5 of these. They just contain treasure.
- THE OTHER SAFES (levels 1-2): The rest of the slots are filled up with these. They contain treasure that adds to the run's final score. Some also contain the combinations of Hint or Decoy Safes.
