# bugs

- belt attachment does not take rotation into account

# tech

- render belt items along a curve

  - can use Curve3D
  - point on corner piece needs control points extended 25% along forward axis
  - point on piece after corner, same

- some kind of diff system for belt item rendering

- belt attachment: input/output type

- belt ghost scene:

  - implement dedicated BeltGhostRenderer
  - fix valid placement detection

- belt: use RefCounted over Node3D?

- generate dynamic collision for belts based on length
  - StaticBody3D can have multiple collision shapes; consider one per segment

# game ideas

- batteries?

  - manganese dioxide (MnO2) -> mangostone
  - zinc
  - alkaline salt
  - ratio mango zinc salt -> 2:1:1
  - battery slot on machines

- alkaline salt + ?? = improved batteries

- later on power poles can connect to battery slots
