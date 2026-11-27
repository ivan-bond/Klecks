import Foundation

private typealias M = MapBank

extension Library {
    static let geschichte: [Topic] = [
        Topic("hochkulturen", subject: "geschichte", title: "Frühe Hochkulturen", subtitle: "Ägypten & Mesopotamien", icon: "sun.max.fill",
              cards: [
                rc("Leben am Nil", "sun.max.fill",
                   "Das alte Ägypten entstand vor über 5.000 Jahren entlang des **Nils**. Jedes Jahr trat der Fluss über die Ufer und ließ fruchtbaren Schlamm zurück. Die Pharaonen ließen sich in **Pyramiden** bestatten – die größte, die Cheops-Pyramide, entstand um 2560 v. Chr.",
                   "Ohne Nil kein Ägypten: Die Flut machte Landwirtschaft in der Wüste möglich."),
                rc("Zwischen zwei Flüssen", "text.book.closed.fill",
                   "**Mesopotamien** lag zwischen **Euphrat** und **Tigris**, größtenteils im heutigen Irak. Die Sumerer entwickelten dort um 3300 v. Chr. die **Keilschrift**, eine der ältesten Schriften der Welt. König **Hammurapi** von Babylon ließ um 1750 v. Chr. Gesetze in Stein meißeln.",
                   "Mesopotamien heißt „Land zwischen den Flüssen“.")
              ],
              questions: [
                mcQ("Welcher Fluss war die Lebensader des alten Ägypten?", right: "Nil", wrong: ["Euphrat", "Tigris", "Jordan"],
                    "Die jährliche Nilflut machte die Felder fruchtbar."),
                mcQ("Welches der sieben antiken Weltwunder steht noch heute?", right: "Pyramiden von Gizeh", wrong: ["Koloss von Rhodos", "Leuchtturm von Alexandria", "Hängende Gärten"],
                    "Die Pyramiden von Gizeh sind das älteste und einzige erhaltene der sieben Weltwunder."),
                tfQ("Kleopatra lebte zeitlich näher an der Mondlandung als am Bau der Cheops-Pyramide.", true,
                    "Zwischen Pyramide und Kleopatra liegen rund 2.500 Jahre, zwischen Kleopatra und 1969 etwa 2.000."),
                mcQ("Welche Schrift entwickelten die Sumerer?", right: "Keilschrift", wrong: ["Hieroglyphen", "Runen", "Lateinisches Alphabet"],
                    "Die Zeichen wurden mit einem Griffel in feuchten Ton gedrückt – daher die keilförmigen Striche."),
                mcQ("Zwischen welchen Flüssen lag Mesopotamien?", right: "Euphrat und Tigris", wrong: ["Nil und Jordan", "Indus und Ganges", "Donau und Rhein"],
                    "Beide Flüsse entspringen in der heutigen Türkei und münden gemeinsam in den Persischen Golf."),
                tfQ("Die Hieroglyphen wurden mithilfe des Steins von Rosette entziffert.", true,
                    "Der Stein enthält denselben Text in drei Schriften. Jean-François Champollion gelang 1822 der Durchbruch."),
                gapQ("Die Herrscher im alten Ägypten nannte man ___.", right: "Pharaonen", wrong: ["Kaiser", "Zaren", "Konsuln"],
                     "Der Pharao galt als Sohn des Sonnengottes."),
                mcQ("Wer ließ eine der ältesten bekannten Gesetzessammlungen aufschreiben?", right: "Hammurapi", wrong: ["Ramses II.", "Tutanchamun", "Nebukadnezar II."],
                    "Der Codex Hammurapi steht auf einer über zwei Meter hohen Steinsäule, heute im Louvre."),
                orderQ("Bring die Ereignisse in die richtige Reihenfolge", ["Erfindung der Keilschrift", "Bau der Cheops-Pyramide", "Codex Hammurapi", "Herrschaft Kleopatras"],
                       "Ca. 3300 v. Chr., ca. 2560 v. Chr., ca. 1750 v. Chr. und 51–30 v. Chr."),
                matchQ("Ordne die Begriffe zu", [("Pharao", "Herrscher Ägyptens"), ("Mumie", "Einbalsamierter Leichnam"), ("Papyrus", "Schreibmaterial aus Schilf"), ("Zikkurat", "Stufentempel Mesopotamiens")],
                       "Viele dieser Begriffe kennen wir dank Grabfunden und Inschriften."),
                tfQ("Das Grab von Tutanchamun wurde 1922 fast unversehrt entdeckt.", true,
                    "Howard Carter fand im Tal der Könige über 5.000 Grabbeigaben, darunter die goldene Totenmaske.")
              ],
              maps: [
                mapCountryQ("Tippe auf das Land, in dem die Pyramiden von Gizeh stehen.", .mediterranean, "EG",
                            "Gizeh liegt am Westufer des Nils, gleich neben Kairo."),
                mapIdentifyQ("Der größte Teil Mesopotamiens liegt in diesem heutigen Land.", .middleEast, "IQ",
                             right: "Irak", wrong: ["Iran", "Saudi-Arabien", "Ägypten"],
                             "Auch Bagdad liegt am Tigris, mitten im alten Mesopotamien.")
              ],
              advanced: [
                mcQ("Welcher Pharao ist für die erste große Pyramide, die Stufenpyramide von Sakkara, bekannt?", right: "Djoser", wrong: ["Cheops", "Chephren", "Echnaton"], "Sein Baumeister Imhotep errichtete sie um 2650 v. Chr."),
                mcQ("Welcher Pharao rückte den Sonnengott Aton in den Mittelpunkt der Religion?", right: "Echnaton", wrong: ["Ramses II.", "Thutmosis III.", "Djoser"], "Nach seinem Tod kehrte Ägypten zu den alten Göttern zurück."),
                gapQ("Das älteste große Heldenepos Mesopotamiens erzählt von König ___.", right: "Gilgamesch", wrong: ["Sargon", "Hammurapi", "Nebukadnezar"], "Das Gilgamesch-Epos enthält auch eine Sintflut-Erzählung."),
                tfQ("Hatschepsut war eine Frau, die als Pharao über Ägypten herrschte.", true, "Sie regierte im 15. Jahrhundert v. Chr. und ließ sich teils mit Königsbart darstellen."),
                mcQ("Auf welchem Zahlensystem beruht die babylonische Mathematik, die unsere 60 Minuten prägt?", right: "Sechzigersystem", wrong: ["Zehnersystem", "Zweiersystem", "Zwanzigersystem"], "Auch die 360 Grad des Kreises gehen darauf zurück.")
              ]),

        Topic("griechenland", subject: "geschichte", title: "Antikes Griechenland", subtitle: "Polis, Philosophen, Olympia", icon: "laurel.leading",
              cards: [
                rc("Die Erfindung der Demokratie", "person.3.fill",
                   "Im 5. Jahrhundert v. Chr. entschieden in **Athen** die Bürger selbst über Gesetze und Kriege – in der Volksversammlung. Mitbestimmen durften allerdings nur freie Männer, nicht Frauen, Sklaven oder Fremde. Das Wort **Demokratie** heißt „Herrschaft des Volkes“.",
                   "Demokratie = demos (Volk) + kratos (Herrschaft)."),
                rc("Denker und Spiele", "brain.head.profile",
                   "Die Philosophen **Sokrates**, sein Schüler **Platon** und dessen Schüler **Aristoteles** prägen unser Denken bis heute. Ab 776 v. Chr. fanden in **Olympia** Spiele zu Ehren des Zeus statt. **Alexander der Große**, ein Schüler des Aristoteles, eroberte ein Reich bis an den Indus.",
                   "Sokrates → Platon → Aristoteles → Alexander.")
              ],
              questions: [
                tfQ("Die Olympischen Spiele der Antike fanden in Olympia statt.", true,
                    "Ab 776 v. Chr. trafen sich Athleten alle vier Jahre im Heiligtum von Olympia."),
                gapQ("Die Demokratie entstand im antiken ___.", right: "Athen", wrong: ["Sparta", "Rom", "Karthago"],
                     "Im 5. Jahrhundert v. Chr. entschieden in Athen freie männliche Bürger in der Volksversammlung."),
                mcQ("Wer war der Lehrer Alexanders des Großen?", right: "Aristoteles", wrong: ["Sokrates", "Platon", "Homer"],
                    "König Philipp II. holte Aristoteles an den Hof, um seinen Sohn zu unterrichten."),
                mcQ("Welche griechische Stadt war für ihre harte militärische Erziehung bekannt?", right: "Sparta", wrong: ["Athen", "Korinth", "Delphi"],
                    "Spartanische Jungen kamen mit sieben Jahren in eine strenge Ausbildung."),
                orderQ("Ordne die Philosophen nach ihrer Lebenszeit", ["Sokrates", "Platon", "Aristoteles"],
                       "Jeder war Schüler des vorherigen."),
                mcQ("Welchem Gott waren die Olympischen Spiele geweiht?", right: "Zeus", wrong: ["Poseidon", "Apollon", "Ares"],
                    "In Olympia stand eine riesige Zeus-Statue – eines der sieben Weltwunder."),
                tfQ("Homer gilt als Dichter der „Ilias“ und der „Odyssee“.", true,
                    "Die Epen erzählen vom Trojanischen Krieg und der Irrfahrt des Odysseus."),
                mcQ("Bis wohin reichte das Reich Alexanders des Großen im Osten?", right: "Bis nach Indien", wrong: ["Bis nach China", "Bis nach Japan", "Nur bis Ägypten"],
                    "Erst am Indus kehrte sein erschöpftes Heer um."),
                matchQ("Gott und Zuständigkeit", [("Zeus", "Göttervater"), ("Poseidon", "Meer"), ("Athene", "Weisheit"), ("Hades", "Unterwelt")],
                       "Die Götter wohnten der Sage nach auf dem Olymp."),
                tfQ("Frauen durften in der Athener Volksversammlung abstimmen.", false,
                    "Nur freie Männer mit Bürgerrecht durften mitbestimmen."),
                mcQ("Was bedeutet das griechische Wort „Polis“?", right: "Stadtstaat", wrong: ["Tempel", "Marktplatz", "Gesetz"],
                    "Von „Polis“ stammt unser Wort „Politik“. Der Marktplatz hieß Agora.")
              ],
              maps: [
                mapCountryQ("Tippe auf das heutige Land, in dem das antike Athen lag.", .mediterranean, "GR",
                            "Athen ist bis heute die Hauptstadt Griechenlands."),
                mapCityQ("Tippe auf Olympia.", .greece, M.griechenland, answer: "Olympia",
                         "Olympia liegt im Westen der Halbinsel Peloponnes."),
                mapCityQ("Tippe auf Sparta.", .greece, M.griechenland, answer: "Sparta",
                         "Sparta lag im Süden der Peloponnes, im Tal des Eurotas.")
              ],
              advanced: [
                mcQ("In welcher Schlacht besiegte Athen 490 v. Chr. die Perser?", right: "Marathon", wrong: ["Salamis", "Thermopylen", "Plataiai"], "Die Legende vom Boten, der nach Athen lief, gab dem Marathonlauf den Namen."),
                mcQ("Wie hießen die beiden Hauptgegner im Peloponnesischen Krieg?", right: "Athen und Sparta", wrong: ["Athen und Persien", "Sparta und Makedonien", "Theben und Korinth"], "Der Krieg dauerte von 431 bis 404 v. Chr. und endete mit Athens Niederlage."),
                gapQ("Das Losverfahren und das Scherbengericht, der ___, gehörten zur Athener Demokratie.", right: "Ostrakismos", wrong: ["Areopag", "Hoplit", "Archon"], "Wer die meisten Scherben mit seinem Namen erhielt, musste für zehn Jahre fort."),
                orderQ("Bring die Ereignisse in die richtige Reihenfolge", ["Erste Olympische Spiele", "Schlacht bei Marathon", "Tod des Sokrates", "Tod Alexanders des Großen"], "776 v. Chr., 490 v. Chr., 399 v. Chr. und 323 v. Chr."),
                mcQ("Welcher Gelehrte entdeckte das Prinzip des Auftriebs?", right: "Archimedes", wrong: ["Pythagoras", "Euklid", "Thales"], "Archimedes lebte in Syrakus auf Sizilien.")
              ]),

        Topic("rom", subject: "geschichte", title: "Römisches Reich", subtitle: "Republik, Kaiser, Untergang", icon: "building.columns.fill",
              cards: [
                rc("Von der Republik zum Kaiserreich", "building.columns.fill",
                   "Rom war lange eine **Republik**, regiert von gewählten Beamten und dem Senat. Nach Bürgerkriegen und der Ermordung **Caesars** 44 v. Chr. übernahm Octavian die Macht. Als **Augustus** wurde er 27 v. Chr. der erste Kaiser.",
                   "Erster Kaiser Roms: Augustus, nicht Caesar."),
                rc("Größe und Untergang", "shield.lefthalf.filled",
                   "Unter Kaiser **Trajan** erreichte das Reich um 117 n. Chr. seine größte Ausdehnung – von Britannien bis Mesopotamien. In Germanien schützte der **Limes** die Grenze. 395 wurde das Reich geteilt: Das **Weströmische Reich** endete 476, das Oströmische mit der Hauptstadt Konstantinopel erst 1453.",
                   "Westrom endet 476, Ostrom 1453.")
              ],
              questions: [
                mcQ("Wann wurde Julius Caesar ermordet?", right: "44 v. Chr.", wrong: ["476 n. Chr.", "753 v. Chr.", "14 n. Chr."],
                    "Caesar wurde an den Iden des März 44 v. Chr. im Senat erstochen."),
                mcQ("Wer war der erste römische Kaiser?", right: "Augustus", wrong: ["Julius Caesar", "Nero", "Konstantin"],
                    "Octavian erhielt 27 v. Chr. den Ehrennamen Augustus."),
                mcQ("Welcher Vulkan verschüttete 79 n. Chr. Pompeji?", right: "Vesuv", wrong: ["Ätna", "Stromboli", "Santorin"],
                    "Die Asche konservierte die Stadt fast 1.700 Jahre lang."),
                tfQ("Der Limes war eine befestigte Grenze des Römischen Reiches in Germanien.", true,
                    "Er war rund 550 Kilometer lang und ist heute UNESCO-Welterbe."),
                mcQ("Wann endete das Weströmische Reich?", right: "476", wrong: ["1453", "800", "44 v. Chr."],
                    "476 setzte der Germane Odoaker den letzten weströmischen Kaiser ab."),
                gapQ("Das Oströmische Reich mit der Hauptstadt ___ bestand bis 1453.", right: "Konstantinopel", wrong: ["Rom", "Athen", "Alexandria"],
                     "1453 eroberten die Osmanen die Stadt – heute heißt sie Istanbul."),
                mcQ("Welche Zwillinge sollen der Sage nach Rom gegründet haben?", right: "Romulus und Remus", wrong: ["Kastor und Pollux", "Apollon und Artemis", "Ares und Hermes"],
                    "Der Sage nach wurden die beiden von einer Wölfin gesäugt."),
                orderQ("Bring die Ereignisse in die richtige Reihenfolge", ["Gründung Roms (Sage)", "Tod Alexanders des Großen", "Ermordung Caesars", "Ende des Weströmischen Reiches"],
                       "753 v. Chr., 323 v. Chr., 44 v. Chr. und 476 n. Chr."),
                matchQ("Ordne die Bauwerke zu", [("Ägypter", "Pyramiden"), ("Griechen", "Parthenon"), ("Römer", "Kolosseum"), ("Maya", "Chichén Itzá")],
                       "Jede Hochkultur hinterließ ihre Wahrzeichen."),
                tfQ("Aus dem Latein der Römer entwickelten sich unter anderem Italienisch, Französisch und Spanisch.", true,
                    "Man nennt sie romanische Sprachen."),
                mcQ("Welche Schlacht im Jahr 9 n. Chr. stoppte die Römer in Germanien?", right: "Varusschlacht", wrong: ["Schlacht bei Cannae", "Schlacht bei Actium", "Schlacht bei Hastings"],
                    "Germanische Stämme unter Arminius vernichteten drei römische Legionen.")
              ],
              maps: [
                mapCityQ("Tippe auf Rom.", .mediterranean, M.antike, answer: "Rom",
                         "Rom liegt am Tiber, etwa in der Mitte der italienischen Westküste."),
                mapCityQ("Tippe auf Karthago, Roms großen Rivalen.", .mediterranean, M.antike, answer: "Karthago",
                         "Karthago lag im heutigen Tunesien. Rom zerstörte die Stadt 146 v. Chr."),
                mapIdentifyQ("Dieses Land war das Kernland des Römischen Reiches.", .mediterranean, "IT",
                             right: "Italien", wrong: ["Griechenland", "Spanien", "Türkei"],
                             "Von der italienischen Halbinsel aus beherrschte Rom den ganzen Mittelmeerraum.")
              ],
              advanced: [
                mcQ("Gegen welchen karthagischen Feldherrn kämpfte Rom, nachdem er mit Elefanten die Alpen überquert hatte?", right: "Hannibal", wrong: ["Hasdrubal", "Hamilkar", "Attila"], "Hannibal zog 218 v. Chr. im Zweiten Punischen Krieg über die Alpen."),
                mcQ("Welcher Kaiser erlaubte 313 mit dem Mailänder Toleranzedikt die freie Ausübung des Christentums?", right: "Konstantin", wrong: ["Diokletian", "Theodosius", "Nero"], "Zur Staatsreligion wurde das Christentum erst 380 unter Theodosius."),
                gapQ("Die Vertreter der einfachen Bürger mit Vetorecht hießen ___.", right: "Volkstribunen", wrong: ["Konsuln", "Zensoren", "Prätoren"], "Das lateinische „veto“ bedeutet „ich verbiete“."),
                orderQ("Bring die Ereignisse in die richtige Reihenfolge", ["Hannibal überquert die Alpen", "Augustus wird Kaiser", "Ausbruch des Vesuvs", "Teilung des Reiches"], "218 v. Chr., 27 v. Chr., 79 n. Chr. und 395 n. Chr."),
                mcQ("Welcher Sklave führte 73 v. Chr. einen großen Aufstand gegen Rom an?", right: "Spartacus", wrong: ["Brutus", "Vercingetorix", "Catilina"], "Der Gladiator konnte erst 71 v. Chr. von Crassus besiegt werden.")
              ]),

        Topic("mittelalter", subject: "geschichte", title: "Mittelalter", subtitle: "Kaiser, Klöster, Kreuzzüge", icon: "shield.lefthalf.filled",
              cards: [
                rc("Karl der Große", "crown.fill",
                   "Der Frankenkönig **Karl** herrschte über ein Reich vom heutigen Frankreich bis nach Norditalien. Am Weihnachtstag des Jahres **800** krönte ihn der Papst in Rom zum Kaiser. Viele sehen in ihm einen „Vater Europas“.",
                   "Jahr 800: Kaiserkrönung Karls des Großen in Rom."),
                rc("Leben im Mittelalter", "house.lodge.fill",
                   "Die meisten Menschen waren **Bauern** und von einem Grundherrn abhängig. Im **Lehnswesen** vergab der König Land an Fürsten, die ihm dafür Treue und Kriegsdienst schuldeten. Mönche schrieben in **Klöstern** Bücher von Hand ab. Ab 1347 tötete die **Pest** etwa ein Drittel der Menschen in Europa.",
                   "Lehnswesen: Land gegen Treue und Dienst.")
              ],
              questions: [
                mcQ("Wer wurde im Jahr 800 in Rom zum Kaiser gekrönt?", right: "Karl der Große", wrong: ["Otto der Große", "Friedrich Barbarossa", "Karl V."],
                    "Papst Leo III. krönte den Frankenkönig am Weihnachtstag 800."),
                mcQ("Welche Seuche tötete im 14. Jahrhundert etwa ein Drittel der Menschen in Europa?", right: "Pest", wrong: ["Pocken", "Cholera", "Grippe"],
                    "Der „Schwarze Tod“ wütete vor allem zwischen 1347 und 1351."),
                gapQ("Die Magna Carta wurde 1215 in ___ besiegelt.", right: "England", wrong: ["Frankreich", "Spanien", "Polen"],
                     "König Johann Ohneland musste darin erstmals Rechte des Adels anerkennen."),
                tfQ("Im Lehnswesen erhielten Vasallen Land und schuldeten dafür Treue und Dienste.", true,
                    "Das geliehene Land hieß Lehen."),
                mcQ("Welche Stadt war das Ziel der Kreuzzüge?", right: "Jerusalem", wrong: ["Rom", "Mekka", "Paris"],
                    "Der erste Kreuzzug begann 1096 auf Aufruf von Papst Urban II."),
                tfQ("1066 eroberte Wilhelm der Eroberer England.", true,
                    "Er siegte in der Schlacht bei Hastings. Der Teppich von Bayeux erzählt davon."),
                orderQ("Bring die Ereignisse in die richtige Reihenfolge", ["Kaiserkrönung Karls des Großen", "Schlacht bei Hastings", "Erster Kreuzzug", "Magna Carta", "Beginn der großen Pest"],
                       "800, 1066, 1096, 1215 und 1347."),
                matchQ("Ordne die Begriffe zu", [("Burg", "Wohn- und Wehrbau"), ("Kloster", "Gemeinschaft von Mönchen"), ("Zunft", "Verband von Handwerkern"), ("Hanse", "Bund von Kaufleuten und Städten")],
                       "Zünfte legten Preise, Qualität und Ausbildung fest."),
                mcQ("Welcher Städtebund beherrschte den Handel an Nord- und Ostsee?", right: "Hanse", wrong: ["Rheinbund", "Deutscher Bund", "Schwäbischer Bund"],
                    "Zur Hanse gehörten zeitweise rund 200 Städte."),
                tfQ("Otto der Große wurde 962 zum Kaiser gekrönt.", true,
                    "Damit begann das Heilige Römische Reich, das bis 1806 bestand."),
                mcQ("Womit wurden Bücher im Mittelalter meist hergestellt?", right: "Von Hand abgeschrieben", wrong: ["Mit der Druckerpresse", "Mit Schreibmaschinen", "Gar nicht"],
                    "Ein einziges Buch konnte Monate Arbeit bedeuten.")
              ],
              maps: [
                mapCityQ("Tippe auf Lübeck, die „Königin der Hanse“.", .germany,
                         [City("Lübeck", 10.69, 53.87), M.koeln, M.muenchen, M.nuernberg, M.leipzig], answer: "Lübeck",
                         "Lübeck war über Jahrhunderte die wichtigste Hansestadt."),
                mapCountryQ("Tippe auf das Land, in dem 1215 die Magna Carta entstand.", .europe, "GB",
                            "England ist heute Teil des Vereinigten Königreichs.")
              ],
              advanced: [
                mcQ("Welcher Konflikt führte 1077 zum Gang nach Canossa?", right: "Investiturstreit", wrong: ["Hundertjähriger Krieg", "Dreißigjähriger Krieg", "Rosenkriege"], "König Heinrich IV. bat Papst Gregor VII. um die Aufhebung des Kirchenbanns."),
                mcQ("Was regelte die Goldene Bulle von 1356 vor allem?", right: "Die Wahl des römisch-deutschen Königs", wrong: ["Die Rechte der Bauern", "Den Handel der Hanse", "Die Kreuzzugssteuer"], "Sieben Kurfürsten erhielten das alleinige Wahlrecht."),
                tfQ("Der Hundertjährige Krieg wurde zwischen England und Frankreich geführt.", true, "Er dauerte mit Unterbrechungen von 1337 bis 1453."),
                gapQ("Die junge Frau, die 1429 die Belagerung von ___ durchbrach, war Jeanne d’Arc.", right: "Orléans", wrong: ["Paris", "Calais", "Reims"], "1431 wurde sie in Rouen verbrannt."),
                mcQ("Welches Jahr markiert die Eroberung Konstantinopels durch die Osmanen?", right: "1453", wrong: ["1204", "1389", "1529"], "Das Datum gilt oft als eines der Enden des Mittelalters.")
              ]),

        Topic("entdeckungen", subject: "geschichte", title: "Entdeckungen & Reformation", subtitle: "Neue Welten, neuer Glaube", icon: "sailboat.fill",
              cards: [
                rc("Druck verändert alles", "book.fill",
                   "Um 1450 entwickelte **Johannes Gutenberg** in Mainz den Buchdruck mit beweglichen Lettern. Bücher wurden viel billiger. Ohne diese Erfindung hätten sich die Schriften **Martin Luthers**, der 1517 die Kirche mit 95 Thesen kritisierte, kaum so schnell verbreitet.",
                   "Gutenberg, Mainz, um 1450 – Luther, Wittenberg, 1517."),
                rc("Aufbruch in neue Welten", "sailboat.fill",
                   "1492 erreichte **Kolumbus** im Auftrag Spaniens Amerika. 1498 fand **Vasco da Gama** den Seeweg nach Indien um Afrika herum. Die Expedition von **Magellan** umsegelte 1519–1522 erstmals die Erde. Für die Menschen in Amerika brachte die Eroberung Krankheiten und Unterdrückung.",
                   "1492 Kolumbus, 1498 da Gama, 1519–1522 erste Weltumsegelung.")
              ],
              questions: [
                mcQ("In welchem Jahr veröffentlichte Martin Luther seine 95 Thesen?", right: "1517", wrong: ["1492", "1555", "1618"],
                    "Die Thesen gegen den Ablasshandel gelten als Beginn der Reformation."),
                mcQ("Wer erfand in Europa den Buchdruck mit beweglichen Lettern?", right: "Johannes Gutenberg", wrong: ["Leonardo da Vinci", "Martin Luther", "Albrecht Dürer"],
                    "Um 1450 druckte Gutenberg in Mainz."),
                tfQ("Christoph Kolumbus erreichte 1492 Amerika.", true,
                    "Er landete auf den Bahamas und glaubte bis zuletzt, in Asien zu sein."),
                matchQ("Wer gehört wozu?", [("Leonardo da Vinci", "Mona Lisa"), ("Martin Luther", "Reformation"), ("Galileo Galilei", "Fernrohr & Sterne"), ("Marco Polo", "Reise nach China")],
                       "Vier Menschen, die das Weltbild Europas verändert haben."),
                mcQ("Wer fand den Seeweg nach Indien um Afrika herum?", right: "Vasco da Gama", wrong: ["Christoph Kolumbus", "Ferdinand Magellan", "Amerigo Vespucci"],
                    "1498 erreichte er Calicut an der Westküste Indiens."),
                tfQ("Magellan kehrte selbst lebend von der ersten Weltumsegelung zurück.", false,
                    "Er starb 1521 auf den Philippinen. Nur ein Schiff schaffte die Heimkehr."),
                gapQ("Amerika wurde nach dem Seefahrer ___ benannt.", right: "Amerigo Vespucci", wrong: ["Christoph Kolumbus", "Ferdinand Magellan", "Vasco da Gama"],
                     "Vespucci erkannte, dass es sich um einen eigenen Kontinent handelt."),
                mcQ("Welches Reich eroberte Hernán Cortés ab 1519?", right: "Das Aztekenreich", wrong: ["Das Inkareich", "Das Mayareich", "Das Osmanische Reich"],
                    "Die Hauptstadt Tenochtitlán lag dort, wo heute Mexiko-Stadt steht."),
                orderQ("Bring die Ereignisse in die richtige Reihenfolge", ["Gutenbergs Buchdruck", "Kolumbus erreicht Amerika", "Luthers 95 Thesen", "Ende der ersten Weltumsegelung"],
                       "Um 1450, 1492, 1517 und 1522."),
                tfQ("Die Renaissance begann in Italien.", true,
                    "Städte wie Florenz waren Zentren der „Wiedergeburt“ antiker Kunst und Wissenschaft."),
                mcQ("Was kritisierte Luther in seinen Thesen besonders?", right: "Den Ablasshandel", wrong: ["Die Kreuzzüge", "Den Buchdruck", "Die Seefahrt"],
                    "Gegen Geld sollten Sündenstrafen erlassen werden – das hielt Luther für falsch.")
              ],
              maps: [
                mapCityQ("Tippe auf Wittenberg, die Stadt der 95 Thesen.", .germany,
                         [City("Wittenberg", 12.65, 51.87), City("Mainz", 8.27, 50.00), City("Augsburg", 10.90, 48.37), M.prag, M.koeln], answer: "Wittenberg",
                         "Wittenberg liegt an der Elbe in Sachsen-Anhalt."),
                mapCityQ("Tippe auf Mainz, die Stadt Gutenbergs.", .germany,
                         [City("Wittenberg", 12.65, 51.87), City("Mainz", 8.27, 50.00), City("Augsburg", 10.90, 48.37), M.prag, M.koeln], answer: "Mainz",
                         "Mainz liegt am Zusammenfluss von Rhein und Main."),
                mapCountryQ("Von welchem heutigen Land aus brach Kolumbus 1492 auf? Tippe darauf.", .europe, "ES",
                            "Er segelte im Auftrag der spanischen Krone los."),
                mapCountryQ("Tippe auf Portugal, die Heimat von Vasco da Gama.", .europe, "PT",
                            "Lissabon war im 16. Jahrhundert einer der reichsten Häfen Europas.")
              ],
              advanced: [
                mcQ("Welcher Vertrag teilte 1494 die neu entdeckte Welt zwischen Spanien und Portugal auf?", right: "Vertrag von Tordesillas", wrong: ["Vertrag von Verdun", "Westfälischer Friede", "Vertrag von Utrecht"], "Wegen dieser Linie spricht man in Brasilien heute Portugiesisch."),
                mcQ("Welcher Astronom stellte die Sonne statt der Erde in die Mitte des Planetensystems?", right: "Nikolaus Kopernikus", wrong: ["Ptolemäus", "Tycho Brahe", "Isaac Newton"], "Sein Hauptwerk erschien 1543."),
                gapQ("Luther übersetzte auf der ___ das Neue Testament ins Deutsche.", right: "Wartburg", wrong: ["Marksburg", "Burg Eltz", "Kaiserburg"], "Dort lebte er 1521/22 als „Junker Jörg“ versteckt."),
                mcQ("Was beendete 1555 vorläufig den Streit zwischen Katholiken und Lutheranern im Reich?", right: "Augsburger Religionsfrieden", wrong: ["Wormser Edikt", "Westfälischer Friede", "Konzil von Trient"], "Der Landesherr bestimmte die Konfession seiner Untertanen."),
                mcQ("Welches Reich in den Anden eroberte Francisco Pizarro?", right: "Inkareich", wrong: ["Aztekenreich", "Maya-Städte", "Reich der Olmeken"], "Der Herrscher Atahualpa wurde 1533 hingerichtet.")
              ]),

        Topic("revolutionen", subject: "geschichte", title: "Revolutionen & Industrie", subtitle: "1789 bis 1871", icon: "gearshape.2.fill",
              cards: [
                rc("Revolution in Frankreich", "flag.fill",
                   "1789 war Frankreich hoch verschuldet, das einfache Volk hungerte, Adel und Kirche zahlten kaum Steuern. Am **14. Juli 1789** stürmten Pariser die **Bastille**. Die Revolution brachte die Erklärung der Menschen- und Bürgerrechte. 1804 krönte sich **Napoleon** selbst zum Kaiser.",
                   "Der 14. Juli ist bis heute Frankreichs Nationalfeiertag."),
                rc("Dampf und Fabriken", "gearshape.2.fill",
                   "Um 1760 begann in England die **Industrielle Revolution**. James Watt verbesserte die **Dampfmaschine**; Fabriken, Eisenbahnen und Städte wuchsen rasant. 1835 fuhr die erste deutsche Eisenbahn von **Nürnberg nach Fürth**. 1871 wurde das **Deutsche Kaiserreich** gegründet.",
                   "1871: Reichsgründung im Spiegelsaal von Versailles.")
              ],
              questions: [
                mcQ("Welches Ereignis gilt als Beginn der Französischen Revolution?", right: "Sturm auf die Bastille", wrong: ["Hinrichtung Ludwigs XVI.", "Krönung Napoleons", "Schlacht bei Waterloo"],
                    "Am 14. Juli 1789 stürmten Pariser das Gefängnis."),
                mcQ("Wer krönte sich 1804 selbst zum Kaiser der Franzosen?", right: "Napoleon Bonaparte", wrong: ["Ludwig XVI.", "Robespierre", "Karl X."],
                    "Bei der Krönung in Notre-Dame setzte er sich die Krone selbst auf."),
                mcQ("In welchem Land begann die Industrielle Revolution?", right: "Großbritannien", wrong: ["Deutschland", "USA", "Frankreich"],
                    "Kohle, Kapital und viele Erfinder machten England zum Vorreiter."),
                tfQ("Die erste deutsche Eisenbahn fuhr 1835 zwischen Nürnberg und Fürth.", true,
                    "Die Lokomotive hieß „Adler“."),
                mcQ("Wo wurde 1871 das Deutsche Kaiserreich ausgerufen?", right: "Im Spiegelsaal von Versailles", wrong: ["In der Paulskirche", "Im Berliner Schloss", "Auf der Wartburg"],
                    "Nach dem Sieg über Frankreich wurde Wilhelm I. dort zum Kaiser proklamiert."),
                gapQ("1848 tagte in der Frankfurter ___ das erste gesamtdeutsche Parlament.", right: "Paulskirche", wrong: ["Frauenkirche", "Hofburg", "Wartburg"],
                     "Die Nationalversammlung arbeitete eine Verfassung aus, die jedoch scheiterte."),
                mcQ("Welche Schlacht beendete 1815 Napoleons Herrschaft endgültig?", right: "Waterloo", wrong: ["Austerlitz", "Jena", "Borodino"],
                    "Waterloo liegt im heutigen Belgien."),
                orderQ("Bring die Ereignisse in die richtige Reihenfolge", ["Sturm auf die Bastille", "Napoleons Kaiserkrönung", "Völkerschlacht bei Leipzig", "Revolution von 1848", "Gründung des Kaiserreichs"],
                       "1789, 1804, 1813, 1848 und 1871."),
                tfQ("Die Völkerschlacht bei Leipzig fand 1813 statt.", true,
                    "Daran erinnert das Völkerschlachtdenkmal, eines der größten Denkmäler Europas."),
                matchQ("Person und Bedeutung", [("Otto von Bismarck", "Erster Reichskanzler"), ("James Watt", "Verbesserte Dampfmaschine"), ("Napoleon", "Kaiser der Franzosen"), ("Karl Marx", "„Das Kapital“")],
                       "Marx kritisierte die Lage der Arbeiter in der Industrialisierung."),
                mcQ("Wer war der erste Reichskanzler des Kaiserreichs?", right: "Otto von Bismarck", wrong: ["Wilhelm II.", "Friedrich Ebert", "Gustav Stresemann"],
                    "Bismarck regierte von 1871 bis 1890.")
              ],
              maps: [
                mapCountryQ("Tippe auf das Land, in dem 1789 die Bastille gestürmt wurde.", .europe, "FR",
                            "Die Bastille stand in Paris."),
                mapCityQ("Tippe auf Leipzig – hier fand 1813 die Völkerschlacht statt.", .germany,
                         [M.leipzig, M.berlin, M.frankfurt, M.muenchen, M.hamburg], answer: "Leipzig",
                         "Über 500.000 Soldaten kämpften rund um die Stadt."),
                mapCountryQ("Tippe auf Belgien, wo Waterloo liegt.", .westEurope, "BE",
                            "Waterloo liegt südlich von Brüssel.")
              ],
              advanced: [
                mcQ("Wie nennt man die Phase der Französischen Revolution, die vor allem mit Robespierre verbunden ist?", right: "Schreckensherrschaft", wrong: ["Restauration", "Direktorium", "Julimonarchie"], "1793/94 wurden Tausende hingerichtet, schließlich auch Robespierre selbst."),
                mcQ("Welcher Kongress ordnete Europa nach Napoleon neu?", right: "Wiener Kongress", wrong: ["Berliner Kongress", "Pariser Friedenskonferenz", "Frankfurter Fürstentag"], "Er tagte 1814/15 unter maßgeblichem Einfluss Metternichs."),
                tfQ("Die Vereinigten Staaten erklärten ihre Unabhängigkeit vor Beginn der Französischen Revolution.", true, "Die Unabhängigkeitserklärung stammt von 1776, der Sturm auf die Bastille von 1789."),
                gapQ("Der Deutsche ___ von 1834 beseitigte viele Zollschranken zwischen den Staaten.", right: "Zollverein", wrong: ["Bund", "Rheinbund", "Nationalverein"], "Er gilt als wirtschaftlicher Vorläufer der Reichseinigung."),
                orderQ("Ordne Bismarcks Kriege und ihre Folge", ["Deutsch-Dänischer Krieg", "Krieg gegen Österreich", "Krieg gegen Frankreich", "Kaiserproklamation in Versailles"], "1864, 1866, 1870 und Januar 1871.")
              ]),

        Topic("weltkriege", subject: "geschichte", title: "Weltkriege", subtitle: "1914 bis 1945", icon: "exclamationmark.triangle.fill",
              cards: [
                rc("Zwei Weltkriege", "exclamationmark.triangle.fill",
                   "Der **Erste Weltkrieg** dauerte von 1914 bis 1918. Der **Zweite Weltkrieg** begann 1939 mit dem deutschen Überfall auf Polen und endete 1945. Er kostete über 60 Millionen Menschen das Leben, darunter die sechs Millionen ermordeten Jüdinnen und Juden des Holocaust.",
                   "1914–1918 und 1939–1945."),
                rc("Weimar und die Diktatur", "building.columns.fill",
                   "Nach 1918 wurde Deutschland eine Republik – die **Weimarer Republik**. Inflation und Weltwirtschaftskrise schwächten sie. Am **30. Januar 1933** wurde **Adolf Hitler** Reichskanzler. Binnen Monaten errichteten die Nationalsozialisten eine Diktatur und verfolgten alle, die nicht in ihr Weltbild passten.",
                   "30. Januar 1933: Beginn der NS-Diktatur.")
              ],
              questions: [
                orderQ("Bring die Ereignisse in die richtige Reihenfolge", ["Beginn des Ersten Weltkriegs", "Ende des Ersten Weltkriegs", "Hitler wird Reichskanzler", "Beginn des Zweiten Weltkriegs", "Kriegsende in Europa"],
                       "1914, 1918, 1933, 1939 und 1945."),
                mcQ("In welcher Stadt beschloss die Nationalversammlung 1919 die erste demokratische Verfassung Deutschlands?", right: "Weimar", wrong: ["Berlin", "Frankfurt am Main", "Bonn"],
                    "Daher der Name Weimarer Republik."),
                mcQ("Welches Attentat gilt als Auslöser des Ersten Weltkriegs?", right: "Das Attentat von Sarajevo", wrong: ["Die Ermordung Caesars", "Das Attentat auf Lincoln", "Der Reichstagsbrand"],
                    "Am 28. Juni 1914 wurde der österreichische Thronfolger Franz Ferdinand erschossen."),
                mcQ("Welcher Vertrag beendete den Ersten Weltkrieg für Deutschland?", right: "Der Versailler Vertrag", wrong: ["Der Westfälische Friede", "Der Vertrag von Maastricht", "Der Wiener Kongress"],
                    "Er wurde 1919 unterzeichnet und legte Deutschland hohe Reparationen auf."),
                tfQ("1923 erlebte Deutschland eine Hyperinflation.", true,
                    "Ein Brot kostete im November 1923 Milliarden Mark."),
                mcQ("Wann wurde Hitler Reichskanzler?", right: "1933", wrong: ["1929", "1939", "1923"],
                    "Reichspräsident Hindenburg ernannte ihn am 30. Januar 1933."),
                gapQ("Mit dem Überfall auf ___ begann am 1. September 1939 der Zweite Weltkrieg.", right: "Polen", wrong: ["Frankreich", "Österreich", "Dänemark"],
                     "Zwei Tage später erklärten Großbritannien und Frankreich Deutschland den Krieg."),
                tfQ("Der Zweite Weltkrieg endete in Europa am 8. Mai 1945.", true,
                    "In Asien kapitulierte Japan erst im September 1945."),
                mcQ("Wer verübte am 20. Juli 1944 ein Attentat auf Hitler?", right: "Claus Schenk Graf von Stauffenberg", wrong: ["Sophie Scholl", "Erwin Rommel", "Georg Elser"],
                    "Die Bombe in der „Wolfsschanze“ verletzte Hitler nur leicht."),
                matchQ("Ordne die Jahre zu", [("1914", "Beginn Erster Weltkrieg"), ("1918", "Ende Erster Weltkrieg"), ("1933", "Hitler wird Reichskanzler"), ("1945", "Ende Zweiter Weltkrieg")],
                       "Vier Jahreszahlen, die man kennen sollte."),
                tfQ("Die USA traten nach dem Angriff auf Pearl Harbor 1941 in den Krieg ein.", true,
                    "Japan griff am 7. Dezember 1941 die US-Flotte auf Hawaii an.")
              ],
              maps: [
                mapIdentifyQ("Mit dem Überfall auf dieses Land begann der Zweite Weltkrieg.", .centralEurope, "PL",
                             right: "Polen", wrong: ["Tschechien", "Ungarn", "Litauen"],
                             "Polen verlor im Krieg etwa ein Sechstel seiner Bevölkerung."),
                mapCityQ("Tippe auf Weimar.", .germany, [M.weimar, M.leipzig, M.dresden, City("Kassel", 9.48, 51.31), M.nuernberg], answer: "Weimar",
                         "In Weimar tagte 1919 die Nationalversammlung, weil es in Berlin zu unruhig war."),
                mapCountryQ("Tippe auf Japan, den Kriegsgegner der USA im Pazifik.", .eastAsia, "JP",
                            "Im August 1945 warfen die USA Atombomben auf Hiroshima und Nagasaki.")
              ],
              advanced: [
                mcQ("Welche Schlacht von 1916 wurde zum Sinnbild des Stellungskriegs zwischen Deutschland und Frankreich?", right: "Verdun", wrong: ["Tannenberg", "Waterloo", "Sedan"], "Hunderttausende starben, ohne dass sich der Frontverlauf wesentlich änderte."),
                mcQ("Welches Gesetz übertrug Hitlers Regierung 1933 die Gesetzgebung ohne den Reichstag?", right: "Ermächtigungsgesetz", wrong: ["Reichstagsbrandverordnung", "Nürnberger Gesetze", "Republikschutzgesetz"], "Im Reichstag stimmte von den anwesenden Fraktionen nur die SPD dagegen."),
                mcQ("Auf welcher Konferenz wurde 1942 die Organisation des Völkermords an den Juden koordiniert?", right: "Wannseekonferenz", wrong: ["Münchner Konferenz", "Potsdamer Konferenz", "Konferenz von Jalta"], "Hohe Beamte und SS-Führer trafen sich am 20. Januar 1942 in einer Villa am Wannsee."),
                gapQ("Die Niederlage bei ___ 1942/43 gilt als ein Wendepunkt des Krieges.", right: "Stalingrad", wrong: ["Moskau", "El Alamein", "Kursk"], "Die 6. Armee wurde eingeschlossen und kapitulierte."),
                orderQ("Bring die Ereignisse in die richtige Reihenfolge", ["Münchner Abkommen", "Überfall auf Polen", "Angriff auf die Sowjetunion", "Landung in der Normandie"], "1938, 1939, 1941 und 1944.")
              ]),

        Topic("kalterkrieg", subject: "geschichte", title: "Kalter Krieg & Einheit", subtitle: "1945 bis 1990", icon: "rectangle.split.2x1.fill",
              cards: [
                rc("Ein Land, zwei Staaten", "rectangle.split.2x1.fill",
                   "1949 entstanden zwei deutsche Staaten: die **Bundesrepublik** im Westen und die **DDR** im Osten. 1961 baute die DDR die **Berliner Mauer**, um die Flucht in den Westen zu stoppen. Sie trennte Familien 28 Jahre lang.",
                   "Mauerbau 1961, Mauerfall 1989."),
                rc("Die friedliche Revolution", "person.3.sequence.fill",
                   "1989 gingen in der DDR Hunderttausende auf die Straße – in **Leipzig** jeden Montag. Am **9. November 1989** öffnete sich die Mauer. Knapp ein Jahr später, am **3. Oktober 1990**, war Deutschland wiedervereinigt.",
                   "Tag der Deutschen Einheit: 3. Oktober.")
              ],
              questions: [
                mcQ("Wann fiel die Berliner Mauer?", right: "1989", wrong: ["1961", "1990", "1985"],
                    "Am Abend des 9. November 1989 öffneten sich die Grenzübergänge."),
                mcQ("An welchem Tag wurde Deutschland wiedervereinigt?", right: "3. Oktober 1990", wrong: ["9. November 1989", "23. Mai 1949", "1. Januar 1991"],
                    "Der 3. Oktober ist seitdem Nationalfeiertag."),
                orderQ("Bring die Ereignisse in die richtige Reihenfolge", ["Gründung der Bundesrepublik", "Bau der Berliner Mauer", "Mondlandung", "Fall der Berliner Mauer", "Wiedervereinigung"],
                       "1949, 1961, 1969, 1989 und 1990."),
                tfQ("Der erste Mensch auf dem Mond war Juri Gagarin.", false,
                    "Gagarin war 1961 der erste Mensch im All. Auf dem Mond stand zuerst Neil Armstrong, 1969."),
                mcQ("Wer war der erste Bundeskanzler der Bundesrepublik?", right: "Konrad Adenauer", wrong: ["Willy Brandt", "Ludwig Erhard", "Helmut Schmidt"],
                    "Adenauer regierte von 1949 bis 1963."),
                tfQ("Das Grundgesetz wurde 1949 verkündet.", true,
                    "Am 23. Mai 1949 – es gilt seit 1990 für ganz Deutschland."),
                mcQ("Welches Bündnis wurde 1949 gegründet?", right: "NATO", wrong: ["Warschauer Pakt", "Europäische Union", "Vereinte Nationen"],
                    "Warschauer Pakt: 1955, UNO: 1945, EU: 1993."),
                gapQ("Im Kalten Krieg standen sich die USA und die ___ gegenüber.", right: "Sowjetunion", wrong: ["Türkei", "Schweiz", "Volksrepublik China"],
                     "Der Konflikt prägte die Welt von etwa 1947 bis 1991."),
                mcQ("In welcher Stadt fanden 1989 die großen Montagsdemonstrationen statt?", right: "Leipzig", wrong: ["Dresden", "Rostock", "Magdeburg"],
                    "Am 9. Oktober 1989 zogen rund 70.000 Menschen friedlich über den Leipziger Ring."),
                tfQ("Die Kubakrise 1962 brachte die Welt an den Rand eines Atomkriegs.", true,
                    "Die Sowjetunion hatte Raketen auf Kuba stationiert, die USA verhängten eine Seeblockade."),
                mcQ("Welcher Bundeskanzler kniete 1970 in Warschau vor dem Ghetto-Denkmal nieder?", right: "Willy Brandt", wrong: ["Helmut Kohl", "Helmut Schmidt", "Konrad Adenauer"],
                    "Der Kniefall wurde zum Symbol der Versöhnung mit Polen.")
              ],
              maps: [
                mapCityQ("Tippe auf Berlin.", .centralEurope, [M.berlin, M.bonn, M.muenchen, M.hamburg, M.wien], answer: "Berlin",
                         "Berlin war von 1961 bis 1989 durch die Mauer geteilt."),
                mapCityQ("Tippe auf Bonn, die frühere Hauptstadt der Bundesrepublik.", .centralEurope, [M.berlin, M.bonn, M.muenchen, M.hamburg, M.wien], answer: "Bonn",
                         "Bonn war von 1949 bis 1990 Hauptstadt, Regierungssitz bis 1999."),
                mapCountryQ("Tippe auf das Land, das die größte Sowjetrepublik war.", .world, "RU",
                            "Russland ist bis heute das flächengrößte Land der Erde.")
              ],
              advanced: [
                mcQ("Wie hieß das US-Programm zum Wiederaufbau Europas nach 1945?", right: "Marshallplan", wrong: ["Morgenthau-Plan", "Truman-Pakt", "Schuman-Plan"], "Offiziell hieß es European Recovery Program."),
                mcQ("Womit reagierten die Westmächte auf die Berlin-Blockade 1948/49?", right: "Mit einer Luftbrücke", wrong: ["Mit einem Landkrieg", "Mit dem Mauerbau", "Mit dem Rückzug aus Berlin"], "Die „Rosinenbomber“ versorgten West-Berlin fast ein Jahr lang."),
                mcQ("Was geschah am 17. Juni 1953 in der DDR?", right: "Ein Volksaufstand wurde niedergeschlagen", wrong: ["Die DDR wurde gegründet", "Die Mauer wurde gebaut", "Honecker trat zurück"], "Sowjetische Panzer beendeten die Proteste."),
                gapQ("Der Reformversuch in der Tschechoslowakei 1968 heißt Prager ___.", right: "Frühling", wrong: ["Herbst", "Sommer", "Winter"], "Truppen des Warschauer Pakts beendeten ihn im August."),
                mcQ("Welcher sowjetische Politiker stand für „Glasnost“ und „Perestroika“?", right: "Michail Gorbatschow", wrong: ["Leonid Breschnew", "Nikita Chruschtschow", "Boris Jelzin"], "Die Begriffe stehen für Offenheit und Umgestaltung.")
              ])
    ]
}
