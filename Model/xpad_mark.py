"""The X-Pad mark: four paddles that form an X, on a 1024 x 1024 canvas. Our own design, used by the app icon and the website."""
import math

def blade(quadrant, inset=0):
    """A paddle from near the center outwards: slim at the hinge, wide at the finger end, slightly bowed.
    The outline is that of a circle that grows while it moves along the bow, so it has no corners.
    `inset` moves the edge inwards, for the inside of a line."""
    r0, r1, bow, n = 84, 366, 30, 48
    a = math.radians(quadrant); ux, uy = math.cos(a), -math.sin(a)
    side = 1 if quadrant in (45, 225) else -1       # bow so the X is symmetric
    px, py = -uy * side, ux * side
    def middle(t): r = r0 + (r1 - r0) * t; b = bow * 4 * t * (1 - t); return 512 + ux * r + px * b, 512 + uy * r + py * b
    def size(t): return 38 + 42 * t - inset
    def edge(t, sign):
        e = 1e-4; (x0, y0), (x1, y1) = middle(t - e), middle(t + e); step = math.hypot(x1 - x0, y1 - y0)
        grow = (size(t + e) - size(t - e)) / step
        return math.atan2(y1 - y0, x1 - x0) + sign * math.acos(-grow)
    def point(t, angle): x, y = middle(t); return x + size(t) * math.cos(angle), y + size(t) * math.sin(angle)
    def cap(t, start, end):
        while end > start: end -= 2 * math.pi
        return [point(t, start + (end - start) * i / n) for i in range(1, n)]
    pts = [point(i / n, edge(i / n, 1)) for i in range(n + 1)] + cap(1, edge(1, 1), edge(1, -1))
    pts += [point(i / n, edge(i / n, -1)) for i in range(n, -1, -1)] + cap(0, edge(0, -1), edge(0, 1))
    return pts
