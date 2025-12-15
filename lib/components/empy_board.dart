import 'dart:math';
import 'package:flutter/material.dart';

import '../const/colors.dart';

class EmptyBoardWidget extends StatelessWidget {
  const EmptyBoardWidget({super.key, this.gridSize = 4});

  final int gridSize;

  @override
  Widget build(BuildContext context) {
    //Get available space from parent
    return LayoutBuilder(
      builder: (context, constraints) {
        // Use the available space from parent, with minimum and maximum limits
        final availableSize = min(constraints.maxWidth, constraints.maxHeight);
        final size = max(240.0, min(availableSize * 0.95, 480.0));
        
        //Decide the size of the tile based on the size of the board minus the space between each tile.
        final sizePerTile = (size / gridSize).floorToDouble();
        final tileSize = sizePerTile - 12.0 - (12.0 / gridSize);
        final boardSize = gridSize * (tileSize + 12.0) + 12.0;
        final totalTiles = gridSize * gridSize;
    
    return Container(
      width: boardSize,
      height: boardSize,
      decoration: BoxDecoration(
          color: boardColor, borderRadius: BorderRadius.circular(6.0)),
      child: Stack(
        children: List.generate(totalTiles, (i) {
          //Calculate row and column for proper positioning
          int row = i ~/ gridSize;
          int col = i % gridSize;
          
          // Calculate position with proper spacing
          var top = row * (tileSize + 12.0) + 12.0;
          var left = col * (tileSize + 12.0) + 12.0;

          return Positioned(
            top: top,
            left: left,
            child: Container(
              width: tileSize,
              height: tileSize,
              decoration: BoxDecoration(
                  color: emptyTileColor,
                  borderRadius: BorderRadius.circular(6.0)),
            ),
          );
        }),
      ),
    );
      },
    );
  }
}
