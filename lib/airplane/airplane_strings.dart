/// English and French text for the Airplane page.
class AirplaneStrings {
  /// True when the page shows French, false for English.
  static bool french = false;

  /// The English text, looked up by key.
  static Map<String, String> english = {
    'title': 'Airplane List',
    'add': 'Add airplane',
    'newPlane': 'New airplane',
    'details': 'Airplane details',
    'type': 'Airplane type (e.g. Airbus A350)',
    'passengers': 'Number of passengers',
    'maxSpeed': 'Maximum speed (km/h)',
    'range': 'Range (km)',
    'seats': 'passengers',
    'submit': 'Submit',
    'update': 'Update',
    'delete': 'Delete',
    'close': 'Close',
    'noPlanes': 'No airplanes yet. Tap "Add airplane".',
    'selectPlane': 'Select an airplane to see its details.',
    'copyTitle': 'Copy previous airplane?',
    'copyText': 'Start with the values of the last airplane you added?',
    'yes': 'Yes, copy',
    'no': 'No, start blank',
    'missingTitle': 'Missing information',
    'missingText': 'Please fill in every field. Passengers, speed and range must be numbers.',
    'ok': 'OK',
    'added': 'Airplane added',
    'updated': 'Airplane updated',
    'deleted': 'Airplane deleted',
    'helpTitle': 'How to use this page',
    'helpText': '1. Tap "Add airplane" to add a plane.\n'
        '2. Fill in all 4 fields and tap Submit.\n'
        '3. Tap a plane in the list to see its details.\n'
        '4. Change a field and tap Update, or tap Delete to remove it.\n'
        '5. Tap the translate button to switch to French.',
    'language': 'Français',
  };

  /// The French text, looked up by key.
  static Map<String, String> frenchText = {
    'title': 'Liste des avions',
    'add': 'Ajouter un avion',
    'newPlane': 'Nouvel avion',
    'details': "Détails de l'avion",
    'type': "Type d'avion (ex. Airbus A350)",
    'passengers': 'Nombre de passagers',
    'maxSpeed': 'Vitesse maximale (km/h)',
    'range': 'Autonomie (km)',
    'seats': 'passagers',
    'submit': 'Soumettre',
    'update': 'Mettre à jour',
    'delete': 'Supprimer',
    'close': 'Fermer',
    'noPlanes': 'Aucun avion. Appuyez sur « Ajouter un avion ».',
    'selectPlane': 'Sélectionnez un avion pour voir ses détails.',
    'copyTitle': "Copier l'avion précédent ?",
    'copyText': 'Commencer avec les valeurs du dernier avion ajouté ?',
    'yes': 'Oui, copier',
    'no': 'Non, formulaire vide',
    'missingTitle': 'Information manquante',
    'missingText': "Veuillez remplir tous les champs. Les passagers, la vitesse et l'autonomie doivent être des nombres.",
    'ok': 'OK',
    'added': 'Avion ajouté',
    'updated': 'Avion mis à jour',
    'deleted': 'Avion supprimé',
    'helpTitle': 'Comment utiliser cette page',
    'helpText': '1. Appuyez sur « Ajouter un avion ».\n'
        '2. Remplissez les 4 champs et appuyez sur Soumettre.\n'
        '3. Appuyez sur un avion pour voir ses détails.\n'
        '4. Modifiez un champ et appuyez sur Mettre à jour, ou sur Supprimer.\n'
        "5. Appuyez sur le bouton de traduction pour passer à l'anglais.",
    'language': 'English',
  };

  /// Returns the text for [key] in the current language.
  static String get(String key) {
    if (french) {
      return frenchText[key] ?? key;
    }
    return english[key] ?? key;
  }
}