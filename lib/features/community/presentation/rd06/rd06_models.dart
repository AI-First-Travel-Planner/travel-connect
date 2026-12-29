enum Rd06Artboard {
  place,
  map,
  checkin,
  nearby,
  eat,
  stay,
  missing,
  save,
  addToTrip,
  rate,
  publicTrips,
  gone,
  fix,
}

class Rd06ScreenArgs {
  const Rd06ScreenArgs(this.name, {this.city, this.artboard});

  final String name;
  final String? city;
  final Rd06Artboard? artboard;
}
