import 'entry.dart';

const incomeCategories = [
  'Gehalt',
  'Nebenjob',
  'Rueckerstattung',
  'Geschenk',
  'Sonstiges',
];

const expenseCategories = [
  '01_Lebensmittel',
  '02_Auto',
  '03_Alltags_Freizeit',
  '04_Geschenke',
  '05_Sonstiges',
  '06_Drogerie',
  '07_Wohnung',
  '08_Kleidung',
  '09_Schreibwaren',
  '10_sonder_Freizeit',
  '11_Fix_Kosten',
];

const noteSuggestionsByCategory = {
  '01_Lebensmittel': ['Supermarkt', 'Baecker', 'Getraenkemarkt'],
  '02_Auto': ['Tanken', 'Werkstatt', 'Parken'],
  '03_Alltags_Freizeit': ['Restaurant', 'Cafe', 'Kino'],
  '04_Geschenke': ['Geburtstag', 'Weihnachten'],
  '06_Drogerie': ['Pflege', 'Hygiene', 'Drogeriemarkt'],
  '07_Wohnung': ['Moebel', 'Reparatur', 'Haushaltsbedarf'],
  '08_Kleidung': ['Kleidung', 'Schuhe'],
  '09_Schreibwaren': ['Buerobedarf', 'Schule / Studium'],
  '10_sonder_Freizeit': ['Urlaub', 'Veranstaltung', 'Ausflug'],
  '11_Fix_Kosten': ['Miete', 'Strom', 'Internet', 'Versicherung'],
};

List<String> categoriesForTransactionType(TransactionType type) {
  return switch (type) {
    TransactionType.income => incomeCategories,
    TransactionType.expense => expenseCategories,
  };
}

String defaultCategoryForTransactionType(TransactionType type) {
  return categoriesForTransactionType(type).first;
}

List<String> noteSuggestionsForCategory(String category) {
  return noteSuggestionsByCategory[category] ?? const [];
}
