import Foundation

func mapCountryQ(_ prompt: String, _ region: MapRegion, _ answer: String, _ explain: String) -> Question {
    Question(kind: .mapCountry(prompt: prompt, region: region, answer: answer), explain: explain)
}

func mapCityQ(_ prompt: String, _ region: MapRegion, _ cities: [City], answer: String, _ explain: String) -> Question {
    Question(kind: .mapCity(prompt: prompt, region: region, cities: cities, answer: answer), explain: explain)
}

func mapIdentifyQ(_ prompt: String, _ region: MapRegion, _ country: String, right: String, wrong: [String], _ explain: String) -> Question {
    Question(kind: .mapIdentify(prompt: prompt, region: region, country: country, options: [right] + wrong), explain: explain)
}

/// Kartenfragen je Fach und Einheit. Länder per ISO-Code, Städte mit Koordinaten (Länge, Breite).
enum MapBank {
    // Häufig gebrauchte Städte
    static let berlin = City("Berlin", 13.40, 52.52)
    static let bonn = City("Bonn", 7.10, 50.73)
    static let hamburg = City("Hamburg", 9.99, 53.55)
    static let muenchen = City("München", 11.58, 48.14)
    static let frankfurt = City("Frankfurt am Main", 8.68, 50.11)
    static let koeln = City("Köln", 6.96, 50.94)
    static let leipzig = City("Leipzig", 12.37, 51.34)
    static let wien = City("Wien", 16.37, 48.21)
    static let prag = City("Prag", 14.42, 50.09)
    static let oslo = City("Oslo", 10.75, 59.91)
    static let stockholm = City("Stockholm", 18.07, 59.33)
    static let kopenhagen = City("Kopenhagen", 12.57, 55.68)
    static let helsinki = City("Helsinki", 24.94, 60.17)
    static let strassburg = City("Straßburg", 7.75, 48.58)
    static let bruessel = City("Brüssel", 4.35, 50.85)
    static let luxemburg = City("Luxemburg", 6.13, 49.61)
    static let paris = City("Paris", 2.35, 48.86)
    static let genf = City("Genf", 6.14, 46.20)
    static let zuerich = City("Zürich", 8.54, 47.37)
    static let newYork = City("New York", -74.01, 40.71)
    static let washington = City("Washington", -77.04, 38.91)
    static let chicago = City("Chicago", -87.63, 41.88)
    static let toronto = City("Toronto", -79.38, 43.65)
    static let atlanta = City("Atlanta", -84.39, 33.75)
    static let dresden = City("Dresden", 13.74, 51.05)
    static let hannover = City("Hannover", 9.73, 52.37)
    static let stuttgart = City("Stuttgart", 9.18, 48.78)
    static let duesseldorf = City("Düsseldorf", 6.78, 51.23)
    static let wiesbaden = City("Wiesbaden", 8.24, 50.08)
    static let nuernberg = City("Nürnberg", 11.08, 49.45)
    static let weimar = City("Weimar", 11.33, 50.98)
    static let antike = [City("Rom", 12.50, 41.90), City("Athen", 23.73, 37.98), City("Karthago", 10.32, 36.85), City("Alexandria", 29.92, 31.20), City("Konstantinopel", 28.98, 41.01)]
    static let griechenland = [City("Athen", 23.73, 37.98), City("Sparta", 22.43, 37.07), City("Olympia", 21.63, 37.64), City("Delphi", 22.50, 38.48), City("Thessaloniki", 22.94, 40.64)]
    static let skandinavien = [City("Oslo", 10.75, 59.91), City("Stockholm", 18.07, 59.33), City("Kopenhagen", 12.57, 55.68), City("Helsinki", 24.94, 60.17), City("Bergen", 5.32, 60.39)]
    static let ostasien = [City("Tokio", 139.69, 35.69), City("Peking", 116.40, 39.90), City("Seoul", 126.98, 37.57), City("Shanghai", 121.47, 31.23), City("Hongkong", 114.17, 22.32)]
    static let afrika = [City("Kairo", 31.24, 30.04), City("Nairobi", 36.82, -1.29), City("Lagos", 3.38, 6.52), City("Kapstadt", 18.42, -33.92), City("Casablanca", -7.59, 33.57)]
    static let landeshauptstaedte = [City("Stuttgart", 9.18, 48.78), City("München", 11.58, 48.14), City("Wiesbaden", 8.24, 50.08), City("Düsseldorf", 6.78, 51.23), City("Hannover", 9.73, 52.37)]
}
