"""The X-Pad mark: four slim paddles that form an X, on a 1024 x 1024 canvas. Our own design, used by the app icon and the website."""
import math

NEAR, FAR = (96, 25), (380, 50)   # distance from the center and radius of each rounded end

def paddle(quadrant, inset=0):
    """A straight paddle: slim near the center, wider at the finger end. `inset` moves the edge inwards, for the inside of a line."""
    a = math.radians(quadrant); ux, uy = math.cos(a), -math.sin(a)
    (r0, w0), (r1, w1) = NEAR, FAR
    lean = math.acos((w0 - w1) / (r1 - r0))   # where the straight sides touch the round ends
    def at(r, w, t): return f"{512 + ux * r + w * (ux * math.cos(t) - uy * math.sin(t)):.1f} {512 + uy * r + w * (uy * math.cos(t) + ux * math.sin(t)):.1f}"
    s, b = w0 - inset, w1 - inset
    return f"M{at(r0, s, lean)}L{at(r1, b, lean)}A{b} {b} 0 1 0 {at(r1, b, -lean)}L{at(r0, s, -lean)}A{s} {s} 0 0 0 {at(r0, s, lean)}Z"
