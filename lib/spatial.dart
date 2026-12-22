/// The sums behind paper folding and cube nets.
library;

import 'dart:math';

import 'reasoning.dart';

/// Paper is a 4 by 4 grid, and holes sit in its cells.
const paperCells = 4;

typedef Paper = ({int x, int y, int w, int h});

const fullPaper = (x: 0, y: 0, w: paperCells, h: paperCells);

/// The paper after folding one half over: 'l' is the left half onto the right,
/// and so on for 'r', 't' (top) and 'b' (bottom).
Paper folded(Paper p, String side) => switch (side) {
  'l' => (x: p.x + p.w ~/ 2, y: p.y, w: p.w ~/ 2, h: p.h),
  'r' => (x: p.x, y: p.y, w: p.w ~/ 2, h: p.h),
  't' => (x: p.x, y: p.y + p.h ~/ 2, w: p.w, h: p.h ~/ 2),
  _ => (x: p.x, y: p.y, w: p.w, h: p.h ~/ 2),
};

/// The paper before each fold, then as it ends up.
List<Paper> foldSteps(String folds) {
  final steps = [fullPaper];
  for (final side in folds.split('')) {
    steps.add(folded(steps.last, side));
  }
  return steps;
}

/// Where the fold [side] made from [before] lies, across or down.
int foldLine(Paper before, String side) => side == 'l' || side == 'r'
    ? before.x + before.w ~/ 2
    : before.y + before.h ~/ 2;

(int, int) reflected((int, int) hole, int line, String side) =>
    side == 'l' || side == 'r'
    ? (2 * line - 1 - hole.$1, hole.$2)
    : (hole.$1, 2 * line - 1 - hole.$2);

/// Every hole once the paper is opened out again.
Set<(int, int)> unfolded(String folds, Iterable<(int, int)> holes) {
  final steps = foldSteps(folds);
  var all = holes.toSet();
  for (var i = folds.length - 1; i >= 0; i--) {
    final line = foldLine(steps[i], folds[i]);
    all = {...all, for (final h in all) reflected(h, line, folds[i])};
  }
  return all;
}

String holeText(Iterable<(int, int)> holes) =>
    (holes.toList()..sort((a, b) => a.$2 != b.$2 ? a.$2 - b.$2 : a.$1 - b.$1))
        .map((h) => '${h.$1}.${h.$2}')
        .join(',');

List<(int, int)> holesFrom(String text) => [
  if (text.isNotEmpty)
    for (final h in text.split(','))
      (int.parse(h.split('.')[0]), int.parse(h.split('.')[1])),
];

typedef Vector = (int, int, int);

Vector _minus(Vector a) => (-a.$1, -a.$2, -a.$3);

int _dot(Vector a, Vector b) => a.$1 * b.$1 + a.$2 * b.$2 + a.$3 * b.$3;

Vector _cross(Vector a, Vector b) => (
  a.$2 * b.$3 - a.$3 * b.$2,
  a.$3 * b.$1 - a.$1 * b.$3,
  a.$1 * b.$2 - a.$2 * b.$1,
);

/// The way each square of a net faces once folded, printed side out. Null if
/// two squares would land on the same side, so it makes no cube.
List<Vector>? foldCube(Cells net) {
  if (net.length != 6) return null;
  // For each square: the way it faces, and which way is right and down on it.
  final frames = <(int, int), (Vector, Vector, Vector)>{
    net.first: ((0, 0, 1), (1, 0, 0), (0, -1, 0)),
  };
  final queue = [net.first];
  while (queue.isNotEmpty) {
    final (x, y) = queue.removeLast();
    final (n, u, v) = frames[(x, y)]!;
    for (final (cell, frame) in [
      ((x + 1, y), (u, _minus(n), v)),
      ((x - 1, y), (_minus(u), n, v)),
      ((x, y + 1), (v, u, _minus(n))),
      ((x, y - 1), (_minus(v), u, n)),
    ]) {
      if (net.contains(cell) && !frames.containsKey(cell)) {
        frames[cell] = frame;
        queue.add(cell);
      }
    }
  }
  if (frames.length != 6) return null;
  final faces = [for (final cell in net) frames[cell]!.$1];
  return faces.toSet().length == 6 ? faces : null;
}

/// Six squares joined edge to edge.
Cells randomNet(Random random) {
  final cells = {(0, 0)};
  while (cells.length < 6) {
    final (x, y) = cells.elementAt(random.nextInt(cells.length));
    cells.add(
      [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)][random.nextInt(4)],
    );
  }
  return tidy(cells);
}

bool hasBlock(Cells cells) => cells.any(
  (c) =>
      cells.contains((c.$1 + 1, c.$2)) &&
      cells.contains((c.$1, c.$2 + 1)) &&
      cells.contains((c.$1 + 1, c.$2 + 1)),
);

int longest(Cells cells) =>
    cells.fold(0, (most, c) => max(most, max(c.$1 + 1, c.$2 + 1)));

/// The names of the six marks, which all look the same however they are turned.
const markNames = ['ring', 'dot', 'box', 'block', 'plus', 'target'];

/// Whether a cube with these faces can show [top], [front] and [right] as drawn.
bool canShow(List<Vector> faces, int top, int front, int right) {
  final (t, f, r) = (faces[top], faces[front], faces[right]);
  return _dot(t, f) == 0 && _dot(_cross(f, r), t) == 1;
}
