import Foundation

/// Alle benutzersichtbaren Texte an einem Ort, lokalisiert. Die Sprache wird beim
/// Start aus der System-Sprache abgeleitet (de/en/fr/es/it, sonst Englisch).
enum Strings {
    static let lang: String = {
        let code = Locale.preferredLanguages.first?.prefix(2).lowercased() ?? "en"
        return ["de", "fr", "es", "it"].contains(String(code)) ? String(code) : "en"
    }()

    private static func s(_ de: String, _ en: String,
                          fr: String? = nil, es: String? = nil, it: String? = nil) -> String {
        switch lang {
        case "de": return de
        case "fr": return fr ?? en
        case "es": return es ?? en
        case "it": return it ?? en
        default:   return en
        }
    }

    // Menueleiste
    static var statusTooltip: String { s("ClickThrough - Ein-Klick-Fensterwechsel", "ClickThrough - one-click window activation") }
    static var menuEnabled: String { s("Aktiv", "Active", fr: "Actif", es: "Activo", it: "Attivo") }
    static var menuSettings: String { s("Einstellungen …", "Settings …", fr: "Réglages …", es: "Ajustes …", it: "Impostazioni …") }
    static var menuCheckUpdate: String { s("Nach Updates suchen …", "Check for updates …", fr: "Rechercher des mises à jour …", es: "Buscar actualizaciones …", it: "Cerca aggiornamenti …") }
    static var menuQuit: String { s("Beenden", "Quit", fr: "Quitter", es: "Salir", it: "Esci") }

    // Einstellungen
    static var settingsTitle: String { s("ClickThrough - Einstellungen", "ClickThrough - Settings") }
    static var tabGeneral: String { s("Allgemein", "General", fr: "Général", es: "General", it: "Generale") }
    static var tabAbout: String { s("Über", "About", fr: "À propos", es: "Acerca de", it: "Informazioni") }
    static var setEnabled: String { s("Klick-Durchreichen aktiv", "Click-through active", fr: "Clic traversant actif", es: "Clic directo activo", it: "Clic diretto attivo") }
    static var setEnabledHint: String { s("Ein Linksklick auf ein Hintergrundfenster holt es nach vorne und löst gleichzeitig das angeklickte Element aus.", "A left click on a background window brings it to the front and triggers the clicked element at the same time.", fr: "Un clic gauche sur une fenêtre en arrière-plan la met au premier plan et déclenche l'élément cliqué.", es: "Un clic izquierdo en una ventana de fondo la trae al frente y activa el elemento a la vez.", it: "Un clic sinistro su una finestra sullo sfondo la porta in primo piano e attiva l'elemento cliccato.") }
    static var setLogin: String { s("Beim Anmelden starten", "Start at login", fr: "Lancer à l'ouverture de session", es: "Iniciar al arrancar", it: "Avvia all'accesso") }
    static var setAutoUpdate: String { s("Updates automatisch installieren", "Install updates automatically", fr: "Installer les mises à jour automatiquement", es: "Instalar actualizaciones automáticamente", it: "Installa aggiornamenti automaticamente") }
    static var aboutGithub: String { s("Auf GitHub ansehen", "View on GitHub", fr: "Voir sur GitHub", es: "Ver en GitHub", it: "Vedi su GitHub") }
    static var permBox: String { s("Bedienungshilfen", "Accessibility", fr: "Accessibilité", es: "Accesibilidad", it: "Accessibilità") }
    static var permGranted: String { s("Freigegeben - alles bereit.", "Granted - all set.", fr: "Accordé - prêt.", es: "Concedido - todo listo.", it: "Concesso - tutto pronto.") }
    static var permMissing: String { s("Noch nicht freigegeben. ClickThrough braucht die Bedienungshilfen-Freigabe.", "Not granted yet. ClickThrough needs Accessibility access.", fr: "Pas encore accordé. ClickThrough a besoin de l'accès Accessibilité.", es: "Aún no concedido. ClickThrough necesita acceso de Accesibilidad.", it: "Non ancora concesso. ClickThrough richiede l'accesso Accessibilità.") }
    static var openAccessibility: String { s("Bedienungshilfen öffnen", "Open Accessibility settings", fr: "Ouvrir Accessibilité", es: "Abrir Accesibilidad", it: "Apri Accessibilità") }

    // Verschieben nach /Applications
    static var moveTitle: String { s("Nach Programme verschieben?", "Move to Applications?", fr: "Déplacer vers Applications ?", es: "¿Mover a Aplicaciones?", it: "Spostare in Applicazioni?") }
    static func moveBody(_ folder: String) -> String { s("ClickThrough läuft gerade aus dem Ordner \(folder). Für automatische Updates und einen festen Platz verschiebst Du es am besten in den Programme-Ordner.", "ClickThrough is running from the \(folder) folder. For automatic updates and a stable location, it is best to move it to the Applications folder.", fr: "ClickThrough s'exécute depuis le dossier \(folder). Pour les mises à jour automatiques et un emplacement stable, mieux vaut le déplacer dans Applications.", es: "ClickThrough se ejecuta desde la carpeta \(folder). Para actualizaciones automáticas y una ubicación estable, conviene moverlo a Aplicaciones.", it: "ClickThrough è in esecuzione dalla cartella \(folder). Per gli aggiornamenti automatici e una posizione stabile, è meglio spostarlo in Applicazioni.") }
    static var moveNow: String { s("Verschieben", "Move", fr: "Déplacer", es: "Mover", it: "Sposta") }
    static var moveLater: String { s("Nicht jetzt", "Not now", fr: "Pas maintenant", es: "Ahora no", it: "Non ora") }

    // Updates
    static func updateTitle(_ v: String) -> String { s("Version \(v) ist verfügbar", "Version \(v) is available") }
    static var updateAvailableLabel: String { s("Was ist neu:", "What's new:", fr: "Nouveautés :", es: "Novedades:", it: "Novità:") }
    static var updateInstall: String { s("Jetzt aktualisieren", "Update now", fr: "Mettre à jour", es: "Actualizar ahora", it: "Aggiorna ora") }
    static var updatePage: String { s("Release-Seite öffnen", "Open release page", fr: "Ouvrir la page de version", es: "Abrir página de la versión", it: "Apri pagina della versione") }
    static var updateLater: String { s("Später", "Later", fr: "Plus tard", es: "Más tarde", it: "Più tardi") }
    static var updateInstalling: String { s("Update wird installiert …", "Installing update …", fr: "Installation de la mise à jour …", es: "Instalando actualización …", it: "Installazione aggiornamento …") }
    static var updateRelaunchHint: String { s("ClickThrough wird heruntergeladen und startet sich neu.", "ClickThrough is downloading and will relaunch.", fr: "ClickThrough se télécharge et redémarre.", es: "ClickThrough se está descargando y se reiniciará.", it: "ClickThrough si sta scaricando e si riavvierà.") }
    static var updateNoneTitle: String { s("ClickThrough ist aktuell", "ClickThrough is up to date", fr: "ClickThrough est à jour", es: "ClickThrough está actualizado", it: "ClickThrough è aggiornato") }
    static func updateNoneBody(_ v: String) -> String { s("Du hast bereits die neueste Version (\(v)).", "You already have the latest version (\(v)).", fr: "Vous avez déjà la dernière version (\(v)).", es: "Ya tienes la última versión (\(v)).", it: "Hai già l'ultima versione (\(v)).") }
    static var updateFailTitle: String { s("Update-Prüfung fehlgeschlagen", "Update check failed", fr: "Échec de la vérification", es: "Fallo al buscar actualizaciones", it: "Controllo aggiornamenti non riuscito") }
    static var updateFailBody: String { s("Die neueste Version konnte nicht abgerufen werden. Bitte später erneut versuchen.", "Couldn't fetch the latest version. Please try again later.", fr: "Impossible de récupérer la dernière version. Réessayez plus tard.", es: "No se pudo obtener la última versión. Inténtalo más tarde.", it: "Impossibile recuperare l'ultima versione. Riprova più tardi.") }

    static var ok: String { s("OK", "OK") }
    static func versionLabel(_ v: String) -> String { s("Version \(v)", "Version \(v)") }
}
