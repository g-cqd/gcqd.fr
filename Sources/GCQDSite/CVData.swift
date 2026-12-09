internal import Esperluette

/// Full CV data (LinkedIn export + verified Wayback programme details + cv.gcqd.fr links).
enum CVData {
    static let title = LocalizedPair(
        en: "iOS Engineer & Technical Coordinator",
        fr: "Ingénieur iOS & coordinateur technique"
    )
    static let location = LocalizedPair(en: "Aachen, Germany", fr: "Aix-la-Chapelle, Allemagne")
    static let summary = LocalizedPair(
        en: "iOS engineer and technical coordinator at Maintastic, on the iOS app of its maintenance management (CMMS) platform. I work mostly in Swift, across iOS and macOS, with a strong interest in design, performance and accessibility. Two master’s degrees, in software engineering and in cybersecurity and AI, and an Apple Developer Academy graduate.",
        fr: "Ingénieur iOS et coordinateur technique chez Maintastic, sur l’app iOS de sa plateforme de GMAO. Je travaille surtout en Swift, sur iOS et macOS, avec un vrai goût pour le design, la performance et l’accessibilité. Titulaire de deux masters, en génie logiciel et en cybersécurité et IA, et diplômé de l’Apple Developer Academy."
    )

    static let experience: [CVEntry] = [
        CVEntry(
            org: "Maintastic",
            url: LocalizedPair(en: "https://www.maintastic.com/", fr: "https://www.maintastic.com/"),
            role: LocalizedPair(en: "iOS Engineer & Technical Coordinator", fr: "Ingénieur iOS & coordinateur technique"),
            kind: LocalizedPair(en: "Full-time", fr: "Temps plein"),
            start: "2025-01",
            end: nil,
            place: location,
            points: [
                LocalizedPair(en: "iOS engineer on the CMMS app since January 2025, technical coordinator since March 2026.", fr: "Ingénieur iOS sur l’app de GMAO depuis janvier 2025, coordinateur technique depuis mars 2026."),
                LocalizedPair(en: "Native Swift and SwiftUI: Swift Concurrency, actor isolation, SOLID.", fr: "Développement natif en Swift et SwiftUI\u{202F}: Swift Concurrency, actor isolation, SOLID."),
                LocalizedPair(en: "Design support with high-fidelity prototypes.", fr: "Soutien au design avec des prototypes haute fidélité.")
            ]
        ),
        CVEntry(
            org: "Aemi Studio",
            url: LocalizedPair(en: "https://aemi.studio", fr: "https://aemi.studio/fr/"),
            role: LocalizedPair(en: "Development & design", fr: "Développement & design"),
            kind: LocalizedPair(en: "Side project, non-profit", fr: "Side project, sans but lucratif"),
            start: "2024",
            end: nil,
            place: nil,
            points: [
                LocalizedPair(en: "Non-profit side project co-run with Giuseppe Casillo. Publishes Cami Calendar, Nad (in partnership with Aploide) and Stations (in beta).", fr: "Side project sans but lucratif mené avec Giuseppe Casillo. Publie Cami Calendar, Nad (en partenariat avec Aploide) et Stations (en bêta).")
            ]
        ),
        CVEntry(
            org: "SERMA Safety & Security",
            url: LocalizedPair(en: "https://www.serma-safety-security.com/en/", fr: "https://www.serma-safety-security.com/"),
            role: LocalizedPair(en: "Web & Mobile Pentester", fr: "Pentester web & mobile"),
            kind: LocalizedPair(en: "Apprenticeship", fr: "Alternance"),
            start: "2021-12",
            end: "2023-09",
            place: LocalizedPair(en: "Paris, France", fr: "Paris"),
            points: [
                LocalizedPair(en: "Security assessments of web and iOS apps: Burp Suite, OWASP ZAP, MobSF, Objection, Frida.", fr: "Audits de sécurité d’applications web et iOS\u{202F}: Burp Suite, OWASP ZAP, MobSF, Objection, Frida."),
                LocalizedPair(en: "Penetration tests under real-world conditions: Metasploit, sqlmap, Hydra; jailbroken devices and Ghidra on iOS.", fr: "Pentests en conditions réelles\u{202F}: Metasploit, sqlmap, Hydra\u{202F}; appareils jailbreakés et Ghidra côté iOS."),
                LocalizedPair(en: "Protocol testing and compliance reports: Nmap, Nessus.", fr: "Tests de protocoles et rapports de conformité\u{202F}: Nmap, Nessus.")
            ]
        ),
        CVEntry(
            org: "XWiki",
            url: LocalizedPair(en: "https://xwiki.com/en/", fr: "https://xwiki.com/fr/"),
            role: LocalizedPair(en: "Web Developer, Security", fr: "Développeur web, sécurité"),
            kind: LocalizedPair(en: "Internship", fr: "Stage"),
            start: "2021-04",
            end: "2021-09",
            place: LocalizedPair(en: "Paris, France", fr: "Paris"),
            points: [
                LocalizedPair(en: "Triaged and fixed security tickets in Java and Maven; published security advisories on GitHub.", fr: "Tri et correction des tickets de sécurité en Java et Maven\u{202F}; publication de security advisories sur GitHub."),
                LocalizedPair(en: "Code audits with SonarQube and Snyk; unit and integration tests with JUnit and Selenium.", fr: "Audits de code avec SonarQube et Snyk\u{202F}; tests unitaires et d’intégration avec JUnit et Selenium.")
            ]
        ),
        CVEntry(
            org: "L’agence Web",
            url: LocalizedPair(en: "https://www.aw-i.com", fr: "https://www.aw-i.com"),
            role: LocalizedPair(en: "Technical SEO Analyst", fr: "Analyste SEO technique"),
            kind: LocalizedPair(en: "Internship", fr: "Stage"),
            start: "2019-04",
            end: "2019-08",
            place: LocalizedPair(en: "Levallois-Perret, France", fr: "Levallois-Perret"),
            points: [
                LocalizedPair(en: "Technical SEO audits: Search Console, Ahrefs, Screaming Frog.", fr: "Audits SEO techniques\u{202F}: Search Console, Ahrefs, Screaming Frog."),
                LocalizedPair(en: "Built automated audit tools in JavaScript and PHP on WordPress, using the Lighthouse API.", fr: "Développement d’outils d’audit automatisés en JavaScript et PHP sur WordPress, via l’API Lighthouse.")
            ]
        )
    ]

    static let education: [CVEducation] = [
        CVEducation(
            org: "Apple Developer Academy",
            url: "https://developeracademy.unina.it",
            degree: LocalizedPair(en: "Swift developer programme", fr: "Formation développeur Swift"),
            start: "2023",
            end: "2024",
            place: LocalizedPair(en: "Università Federico II, Naples", fr: "Université Federico II, Naples"),
            focus: nil,
            topics: LocalizedPair(en: "iOS and macOS development with Swift and SwiftUI, UI and UX design, project management", fr: "Développement iOS et macOS avec Swift et SwiftUI, design UI et UX, gestion de projet")
        ),
        CVEducation(
            org: "EFREI Paris",
            url: "https://www.efrei.fr",
            degree: LocalizedPair(en: "MSc, Cybersecurity & Artificial Intelligence", fr: "MSc, Cybersécurité & intelligence artificielle"),
            start: "2021-08",
            end: "2023-07",
            place: LocalizedPair(en: "work-study, RNCP level 7", fr: "en alternance, RNCP niveau 7"),
            focus: LocalizedPair(en: "Security experts who use AI and machine learning to detect, monitor and respond to threats, with management, law, audit and risk on the side.", fr: "Former des experts en cybersécurité qui s’appuient sur l’IA et le machine learning pour détecter, surveiller et répondre aux menaces, avec du management, du droit, de l’audit et de la gestion des risques."),
            topics: LocalizedPair(en: "Cryptology & malware analysis, pentesting, forensics & post-mortem analysis, reverse engineering, network, mobile & industrial security, security policy; machine & deep learning, data science; distributed, embedded & multi-agent systems; cloud, IoT, blockchain; project & risk management", fr: "Cryptologie & analyse de malwares, pentest, forensic & analyse post-mortem, reverse engineering, sécurité réseau, mobile & industrielle, politique de sécurité\u{202F}; machine learning, deep learning, data science\u{202F}; systèmes distribués, embarqués & multi-agents\u{202F}; cloud, IoT, blockchain\u{202F}; gestion de projet & des risques")
        ),
        CVEducation(
            org: "Université Paris-Saclay",
            url: "https://www.universite-paris-saclay.fr",
            degree: LocalizedPair(en: "Master’s in Computer Science, CILS track", fr: "Master Informatique, parcours CILS"),
            start: "2019",
            end: "2021",
            place: LocalizedPair(en: "Évry campus", fr: "site d’Évry"),
            focus: LocalizedPair(en: "Conception et Intelligence des Logiciels et Systèmes: software design for self-managing distributed systems, which configure, optimise, protect and repair themselves.", fr: "Conception et Intelligence des Logiciels et Systèmes\u{202F}: conception logicielle de systèmes répartis autogérés, qui se configurent, s’optimisent, se protègent et se réparent eux-mêmes."),
            topics: LocalizedPair(en: "Formal specification & verification, model checking, static analysis, runtime verification, testing of complex systems, distributed systems, multi-agent systems, game theory, machine and reinforcement learning, optimisation, cryptography; R&D internship", fr: "Spécification et vérification formelles, model checking, analyse statique, vérification à l’exécution, test de systèmes complexes, systèmes répartis, systèmes multi-agents, théorie des jeux, apprentissage automatique et par renforcement, optimisation, cryptographie\u{202F}; stage de R&D")
        ),
        CVEducation(
            org: "Université d’Évry",
            url: "https://www.univ-evry.fr/accueil.html",
            degree: LocalizedPair(en: "Bachelor’s (Licence) in Computer Science, CILS track", fr: "Licence Informatique, parcours CILS"),
            start: "2016",
            end: "2019",
            place: nil,
            focus: LocalizedPair(en: "Third-year specialisation in software design: designing algorithms, applications and systems to a specification, and assessing their complexity and correctness.", fr: "Spécialisation en troisième année en conception logicielle\u{202F}: concevoir des algorithmes, des applications et des systèmes selon un cahier des charges, et en évaluer la complexité et la validité."),
            topics: LocalizedPair(en: "Imperative, functional, object-oriented and systems programming, algorithms, language theory, logic, databases, networks, computer architecture, web development", fr: "Programmation impérative, fonctionnelle, objet et système, algorithmique, théorie des langages, logique, bases de données, réseaux, architecture, développement web")
        )
    ]

    static let skills: [(LocalizedPair, LocalizedPair)] = [
        (LocalizedPair(en: "Apple platforms", fr: "Plateformes Apple"), LocalizedPair(en: "Swift, SwiftUI, Swift Concurrency, Swift Package Manager, iOS, iPadOS, macOS", fr: "Swift, SwiftUI, Swift Concurrency, Swift Package Manager, iOS, iPadOS, macOS")),
        (LocalizedPair(en: "Developer tools", fr: "Outils dev"), LocalizedPair(en: "Static analysis, Language Server Protocol, Model Context Protocol, Git, GitHub, Jira", fr: "Analyse statique, Language Server Protocol, Model Context Protocol, Git, GitHub, Jira")),
        (LocalizedPair(en: "Security", fr: "Sécurité"), LocalizedPair(en: "Web and iOS pentesting, reverse engineering, Burp Suite, Frida, Ghidra, Nmap, SonarQube", fr: "Pentest web et iOS, reverse engineering, Burp Suite, Frida, Ghidra, Nmap, SonarQube")),
        (LocalizedPair(en: "Web", fr: "Web"), LocalizedPair(en: "HTML, CSS, JavaScript, PHP, SQL, WordPress, SEO", fr: "HTML, CSS, JavaScript, PHP, SQL, WordPress, SEO")),
        (LocalizedPair(en: "Other languages", fr: "Autres langages"), LocalizedPair(en: "Java, Python", fr: "Java, Python")),
        (LocalizedPair(en: "Design", fr: "Design"), LocalizedPair(en: "UI and UX design, typography, high-fidelity prototypes", fr: "Design UI et UX, typographie, prototypes haute fidélité"))
    ]

    static let awards: [CVNamedItem] = [
        CVNamedItem(name: "Nuit de l’Info", detail: LocalizedPair(en: "gold medal", fr: "médaille d’or"), when: LocalizedPair(en: "2018", fr: "2018"), url: "https://nuitdelinfo.com/nuitinfo/defis2018:archives#defi207"),
        CVNamedItem(name: "SecNumacadémie", detail: LocalizedPair(en: "ANSSI’s cybersecurity MOOC", fr: "le MOOC cybersécurité de l’ANSSI"), when: LocalizedPair(en: "2022", fr: "2022"), url: "https://secnumacademie.gouv.fr"),
        CVNamedItem(name: "TryHackMe", detail: LocalizedPair(en: "Jr Penetration Tester, Pre Security and Complete Beginner paths", fr: "parcours Jr Penetration Tester, Pre Security et Complete Beginner"), when: LocalizedPair(en: "2022", fr: "2022"), url: "https://tryhackme.com/path/outline/jrpenetrationtester")
    ]

    static let involvement: [CVNamedItem] = [
        CVNamedItem(name: "Association Info Evry", detail: LocalizedPair(en: "Vice-President, President, then Honorary President; organised the Nuit de l’Info", fr: "vice-président, président, puis président d’honneur\u{202F}; organisation de la Nuit de l’Info"), when: LocalizedPair(en: "Since 2019", fr: "Depuis 2019"), url: "https://asso.info-evry.fr"),
        CVNamedItem(name: "Apple Developer Academy", detail: LocalizedPair(en: "former Alumni Board member", fr: "ancien membre de l’Alumni Board"), when: LocalizedPair(en: "2024–2025", fr: "2024–2025"), url: "https://developeracademy.unina.it"),
        CVNamedItem(name: "Efrei Picture Studio", detail: LocalizedPair(en: "training and team lead", fr: "responsable formation et cohésion"), when: LocalizedPair(en: "Since 2022", fr: "Depuis 2022"), url: nil),
        CVNamedItem(name: "iGEM Évry Paris-Saclay", detail: LocalizedPair(en: "web developer", fr: "développeur web"), when: LocalizedPair(en: "2020", fr: "2020"), url: "https://igem-evry.org")
    ]

    static let languages: [(LocalizedPair, LocalizedPair)] = [
        (LocalizedPair(en: "French", fr: "Français"), LocalizedPair(en: "native", fr: "langue maternelle")),
        (LocalizedPair(en: "English", fr: "Anglais"), LocalizedPair(en: "C1–C2", fr: "C1–C2"))
    ]

    static let interests = LocalizedPair(
        en: "Interface design, photography, cycling, running.",
        fr: "Design d’interface, photographie, cyclisme, course à pied."
    )
}
