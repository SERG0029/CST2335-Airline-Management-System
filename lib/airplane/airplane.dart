/// One airplane owned by the airline.
class Airplane {
  /// Unique id from the database. Null for a new plane.
  final int? id;

  /// The airplane type, for example "Airbus A350".
  final String type;

  /// How many passengers the plane can carry.
  final int passengers;

  /// The maximum speed, in km/h.
  final int maxSpeed;

  /// How far the plane can fly, in km.
  final int range;

  /// Creates an airplane. Pass null for [id] when the plane is new.
  Airplane(this.id, this.type, this.passengers, this.maxSpeed, this.range);

  /// Creates an airplane from one database row.
  static Airplane fromMap(Map<String, dynamic> row) {
    return Airplane(
      row['id'],
      row['type'],
      row['passengers'],
      row['maxSpeed'],
      row['planeRange'],
    );
  }

  /// Turns this airplane into a database row. The id is left out
  /// because the database creates it.
  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'passengers': passengers,
      'maxSpeed': maxSpeed,
      'planeRange': range,
    };
  }
}