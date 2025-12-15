import 'package:json_annotation/json_annotation.dart';

part 'tile.g.dart';

@JsonSerializable(anyMap: true)
class Tile {
  //Unique id used as ValueKey for the TileWidget
  final String id;
  //The number on the tile
  final int value;
  //The index of the tile on the board from which the position of the tile will be calculated
  final int index;
  //The next index of the tile on the board
  final int? nextIndex;
  //Whether the tile was merged with another tile
  final bool merged;

  Tile(this.id, this.value, this.index, {this.nextIndex, this.merged = false});

  //Calculate the current top position based on the current index
  double getTop(double size, [int gridSize = 4]) {
    int row = index ~/ gridSize;
    return row * (size + 12.0) + 12.0;
  }

  //Calculate the current left position based on the current index
  double getLeft(double size, [int gridSize = 4]) {
    int col = index % gridSize;
    return col * (size + 12.0) + 12.0;
  }

  //Calculate the next top position based on the next index
  double? getNextTop(double size, [int gridSize = 4]) {
    if (nextIndex == null) return null;
    int row = nextIndex! ~/ gridSize;
    return row * (size + 12.0) + 12.0;
  }

  //Calculate the next top position based on the next index
  double? getNextLeft(double size, [int gridSize = 4]) {
    if (nextIndex == null) return null;
    int col = nextIndex! % gridSize;
    return col * (size + 12.0) + 12.0;
  }

  //Create an immutable copy of the tile
  Tile copyWith(
          {String? id, int? value, int? index, int? nextIndex, bool? merged}) =>
      Tile(id ?? this.id, value ?? this.value, index ?? this.index,
          nextIndex: nextIndex ?? this.nextIndex,
          merged: merged ?? this.merged);

  //Create a Tile from json data
  factory Tile.fromJson(Map<String, dynamic> json) => _$TileFromJson(json);

  //Generate json data from the Tile
  Map<String, dynamic> toJson() => _$TileToJson(this);
}
