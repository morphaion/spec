#!/bin/sh
# Scholar's mate, recorded move by move: 1. e4 e5 2. Bc4 Nc6 3. Qh5 Nf6 4. Qxf7#
# Squares are (file, rank) with a = 1, so e4 = (5, 4).
#
# `morph record` is a proposal (examples/ipod, GAP-I2); not runnable yet.
# Each record is one event group, checked against the invariants in
# game.morph before it is committed. The set-up (32 pieces on their
# starting squares) is one group, omitted here.
set -e

morph record Transitioned target=g1 from=scheduled to=playing

morph record Moved game=g1 piece=w-pawn-e to_file=5 to_rank=4        # 1. e4
morph record Moved game=g1 piece=b-pawn-e to_file=5 to_rank=5        #    e5
morph record Moved game=g1 piece=w-bishop-f to_file=3 to_rank=4      # 2. Bc4
morph record Moved game=g1 piece=b-knight-b to_file=3 to_rank=6      #    Nc6
morph record Moved game=g1 piece=w-queen to_file=8 to_rank=5         # 3. Qh5
morph record Moved game=g1 piece=b-knight-g to_file=6 to_rank=6      #    Nf6??

# 4. Qxf7: the capture and the move are one group (axiom 4).
morph record --group \
  Captured game=g1 piece=b-pawn-f \
  Moved    game=g1 piece=w-queen to_file=6 to_rank=7

# Checkmate is not derived (GAP-CH1): the arbiter records it.
morph record Transitioned target=g1 to=finished result=white_wins reason=checkmate

# Rejected examples, each by an invariant at commit:
#   Moved piece=b-pawn-e …         as the first move  -> TakeTurns
#   Kxf7 (black king takes the queen) after move 4      -> OwnKingSafe:
#     the bishop on c4 attacks f7, so after a black move Black's king
#     would stand in check. Every other black move fails the same way,
#     which is what checkmate means, and what the model cannot yet say
#     (GAP-CH1).
