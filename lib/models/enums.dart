enum Genre {
  action,
  comedy,
  drama,
  horror,
  scifi,
  thriller;

  String get displayName {
    switch (this) {
      case Genre.action:
        return 'Боевик';
      case Genre.comedy:
        return 'Комедия';
      case Genre.drama:
        return 'Драма';
      case Genre.horror:
        return 'Ужасы';
      case Genre.scifi:
        return 'Фантастика';
      case Genre.thriller:
        return 'Триллер';
    }
  }
}

enum AgeRating {
  g,
  pg13,
  pg16,
  pg18;

  String get displayName {
    switch (this) {
      case AgeRating.g:
        return '0+';
      case AgeRating.pg13:
        return '13+';
      case AgeRating.pg16:
        return '16+';
      case AgeRating.pg18:
        return '18+';
    }
  }
}
