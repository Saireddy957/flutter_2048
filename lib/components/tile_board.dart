import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../const/colors.dart';
import '../managers/board.dart';

import 'animated_tile.dart';
import 'button.dart';

class TileBoardWidget extends ConsumerWidget {
  const TileBoardWidget({
    super.key, 
    required this.moveAnimation, 
    required this.scaleAnimation,
    this.gridSize = 4,
  });

  final CurvedAnimation moveAnimation;
  final CurvedAnimation scaleAnimation;
  final int gridSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final board = ref.watch(boardManager(gridSize));

    return LayoutBuilder(
      builder: (context, constraints) {
        // Use the available space from parent, with minimum and maximum limits
        final availableSize = min(constraints.maxWidth, constraints.maxHeight);
        final size = max(240.0, min(availableSize * 0.95, 480.0));
        
        //Decide the size of the tile based on the size of the board minus the space between each tile.
        final sizePerTile = (size / gridSize).floorToDouble();
        final tileSize = sizePerTile - 12.0 - (12.0 / gridSize);
        final boardSize = gridSize * (tileSize + 12.0) + 12.0;
    
    return SizedBox(
      width: boardSize,
      height: boardSize,
      child: Stack(
        children: [
          ...List.generate(board.tiles.length, (i) {
            var tile = board.tiles[i];

            return AnimatedTile(
              key: ValueKey(tile.id),
              tile: tile,
              moveAnimation: moveAnimation,
              scaleAnimation: scaleAnimation,
              size: tileSize,
              gridSize: gridSize,
              //In order to optimize performances and prevent unneeded re-rendering the actual tile is passed as child to the AnimatedTile
              //as the tile won't change for the duration of the movement (apart from it's position)
              child: Container(
                width: tileSize,
                height: tileSize,
                decoration: BoxDecoration(
                    color: tileColors[tile.value],
                    borderRadius: BorderRadius.circular(6.0)),
                child: Center(
                    child: Text(
                  '${tile.value}',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 32.0,
                      color: tile.value < 8 ? textColor : textColorWhite),
                )),
              ),
            );
          }),
          if (board.over)
            Positioned.fill(
                child: Container(
              color: overlayColor,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    board.won ? 'You win!' : 'Game over!',
                    style: const TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 64.0),
                  ),
                  ButtonWidget(
                    text: board.won ? 'New Game' : 'Try again',
                    onPressed: () {
                      ref.read(boardManager(gridSize).notifier).newGame();
                    },
                  )
                ],
              ),
            ))
        ],
      ),
    );
      },
    );
  }
}
