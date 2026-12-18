import Foundation

enum L10nCatalog {
    static func string(_ key: String, language: ResolvedLanguage) -> String {
        if let value = table[key]?[language] { return value }
        if let value = table[key]?[.english] { return value }
        if let value = table[key]?[.zhHans] { return value }
        return key
    }

    // language -> text
    private static let table: [String: [ResolvedLanguage: String]] = {
        var t: [String: [ResolvedLanguage: String]] = [:]
        func add(_ key: String, _ values: [ResolvedLanguage: String]) { t[key] = values }

        // Markers: zh, en, ja, de, fr, ko, es
        func all(_ zh: String, _ en: String, _ ja: String, _ de: String, _ fr: String, _ ko: String, _ es: String) -> [ResolvedLanguage: String] {
            [.zhHans: zh, .english: en, .japanese: ja, .german: de, .french: fr, .korean: ko, .spanish: es]
        }

        add("app.name", all(
            "系统数据清除器", "System Data Cleaner", "システムデータクリーナー",
            "Systemdaten-Reiniger", "Nettoyeur de données système", "시스템 데이터 클리너", "Limpiador de datos del sistema"
        ))
        add("language.system", all(
            "跟随系统", "System", "システム設定に従う",
            "Systemsprache", "Langue du système", "시스템 언어", "Idioma del sistema"
        ))
        add("language.title", all(
            "语言", "Language", "言語", "Sprache", "Langue", "언어", "Idioma"
        ))
        add("menu.clean", all(
            "清理", "Clean", "クリーンアップ", "Bereinigen", "Nettoyer", "정리", "Limpiar"
        ))
        add("action.rescan", all(
            "重新扫描", "Rescan", "再スキャン", "Erneut scannen", "Rescanner", "다시 스캔", "Volver a escanear"
        ))
        add("action.back_overview", all(
            "返回概览", "Back to Overview", "概要に戻る",
            "Zur Übersicht", "Retour à l’aperçu", "개요로", "Volver al resumen"
        ))
        add("action.clean_selected", all(
            "清理所选…", "Clean Selected…", "選択項目を削除…",
            "Auswahl bereinigen…", "Nettoyer la sélection…", "선택 항목 정리…", "Limpiar selección…"
        ))
        add("action.select_safe", all(
            "全选安全项", "Select Safe Items", "安全な項目をすべて選択",
            "Sichere Elemente auswählen", "Sélectionner les éléments sûrs", "안전한 항목 모두 선택", "Seleccionar elementos seguros"
        ))
        add("action.select_all", all(
            "全选", "Select All", "すべて選択", "Alles auswählen", "Tout sélectionner", "모두 선택", "Seleccionar todo"
        ))
        add("action.deselect_all", all(
            "取消全选", "Deselect All", "選択解除", "Auswahl aufheben", "Tout désélectionner", "선택 해제", "Deseleccionar todo"
        ))
        add("action.cancel", all(
            "取消", "Cancel", "キャンセル", "Abbrechen", "Annuler", "취소", "Cancelar"
        ))
        add("action.ok", all(
            "好", "OK", "OK", "OK", "OK", "확인", "Aceptar"
        ))
        add("action.clean", all(
            "清理所选", "Clean Selected", "選択を削除",
            "Auswahl bereinigen", "Nettoyer la sélection", "선택 정리", "Limpiar selección"
        ))
        add("action.cleaning", all(
            "清理中…", "Cleaning…", "削除中…", "Bereinigung…", "Nettoyage…", "정리 중…", "Limpiando…"
        ))
        add("action.clean_size", all(
            "清理 %@", "Clean %@", "%@ を削除", "%@ bereinigen", "Nettoyer %@", "%@ 정리", "Limpiar %@"
        ))

        add("nav.overview", all(
            "储存空间概览", "Storage Overview", "ストレージ概要",
            "Speicherübersicht", "Aperçu du stockage", "저장 공간 개요", "Resumen de almacenamiento"
        ))
        add("sidebar.categories", all(
            "可清理类别", "Cleanup Categories", "クリーンアップカテゴリ",
            "Bereinigungskategorien", "Catégories de nettoyage", "정리 범주", "Categorías de limpieza"
        ))
        add("sidebar.reference", all(
            "参考", "Reference", "参考", "Referenz", "Référence", "참고", "Referencia"
        ))
        add("sidebar.selected", all(
            "已选 %@", "Selected %@", "選択中 %@", "Ausgewählt %@", "Sélectionné %@", "선택됨 %@", "Seleccionado %@"
        ))
        add("sidebar.hint", all(
            "含 AI 模型、包缓存、应用数据、卸载残余等；与系统设置数字可能不一致",
            "Includes AI models, package caches, app data, leftovers; totals may differ from System Settings.",
            "AIモデル、パッケージキャッシュ、アプリデータ、残骸などを含みます。システム設定の数値と一致しない場合があります。",
            "Enthält KI-Modelle, Paketcaches, App-Daten und Reste; Werte können von den Systemeinstellungen abweichen.",
            "Inclut modèles IA, caches de paquets, données d’apps et résidus ; les totaux peuvent différer des Réglages Système.",
            "AI 모델, 패키지 캐시, 앱 데이터, 잔여 파일 포함. 시스템 설정 수치와 다를 수 있습니다.",
            "Incluye modelos de IA, cachés, datos de apps y restos; puede diferir de Ajustes del Sistema."
        ))
        add("disk.used", all(
            "已用 %@", "Used %@", "使用済み %@", "Belegt %@", "Utilisé %@", "사용됨 %@", "Usado %@"
        ))
        add("disk.available", all(
            "可用 %@", "Available %@", "空き %@", "Verfügbar %@", "Disponible %@", "사용 가능 %@", "Disponible %@"
        ))

        add("status.ready", all(
            "准备扫描", "Ready to scan", "スキャン準備完了",
            "Bereit zum Scannen", "Prêt à analyser", "스캔 준비", "Listo para escanear"
        ))
        add("status.scanning", all(
            "正在扫描可清理项目…", "Scanning cleanable items…", "削除可能な項目をスキャン中…",
            "Scanne bereinigbare Elemente…", "Analyse des éléments nettoyables…", "정리 가능 항목 스캔 중…", "Escaneando elementos limpiables…"
        ))
        add("status.found", all(
            "发现可清理约 %@", "Found about %@ cleanable", "削除可能 約 %@",
            "Etwa %@ bereinigbar gefunden", "Environ %@ nettoyables trouvés", "약 %@ 정리 가능", "Se encontró aproximadamente %@ limpiable"
        ))
        add("status.cleaning", all(
            "正在清理…", "Cleaning…", "クリーンアップ中…",
            "Bereinigung läuft…", "Nettoyage en cours…", "정리 중…", "Limpiando…"
        ))
        add("status.cleaning_name", all(
            "正在清理：%@", "Cleaning: %@", "削除中：%@",
            "Bereinige: %@", "Nettoyage : %@", "정리 중: %@", "Limpiando: %@"
        ))
        add("status.freed", all(
            "已释放约 %@", "Freed about %@", "約 %@ を解放",
            "Etwa %@ freigegeben", "Environ %@ libérés", "약 %@ 확보", "Se liberó aproximadamente %@"
        ))
        add("status.analyzing", all(
            "正在分析储存空间…", "Analyzing storage…", "ストレージを分析中…",
            "Speicher wird analysiert…", "Analyse du stockage…", "저장 공간 분석 중…", "Analizando almacenamiento…"
        ))

        add("bar.none_selected", all(
            "尚未勾选清理项", "No items selected", "項目未選択",
            "Keine Elemente ausgewählt", "Aucun élément sélectionné", "선택된 항목 없음", "Ningún elemento seleccionado"
        ))
        add("bar.selected_count", all(
            "已选择 %d 项", "%d items selected", "%d 件選択中",
            "%d Elemente ausgewählt", "%d éléments sélectionnés", "%d개 선택됨", "%d elementos seleccionados"
        ))
        add("bar.hint_select", all(
            "在列表中勾选要清理的项目", "Check items in the list to clean", "リストで削除する項目を選択",
            "Elemente in der Liste zum Bereinigen auswählen", "Cochez les éléments à nettoyer", "목록에서 정리할 항목을 선택하세요", "Marque elementos de la lista para limpiar"
        ))
        add("bar.hint_free", all(
            "预计可释放 %@", "Estimated reclaim %@", "解放見込み %@",
            "Geschätzt freigebbar %@", "Espace estimé %@", "예상 확보 %@", "Estimado a liberar %@"
        ))

        add("confirm.title", all(
            "确认清理？", "Confirm cleanup?", "削除を確認しますか？",
            "Bereinigung bestätigen?", "Confirmer le nettoyage ?", "정리를 확인할까요?", "¿Confirmar limpieza?"
        ))
        add("confirm.body", all(
            "将处理 %d 项，约 %@。", "Will process %d items, about %@.", "%d 件（約 %@）を処理します。",
            "%d Elemente werden verarbeitet, etwa %@.", "%d éléments seront traités, environ %@.", "%d개 항목(약 %@)을 처리합니다.", "Se procesarán %d elementos, aproximadamente %@."
        ))
        add("confirm.uninstall", all(
            "所选包含应用卸载：应用会移入废纸篓，并尝试删除勾选到的残余文件。",
            "Selection includes app uninstalls: apps move to Trash and leftovers are removed.",
            "アプリのアンインストールが含まれます。アプリはゴミ箱へ移され、残骸も削除されます。",
            "Auswahl enthält Deinstallationen: Apps landen im Papierkorb, Reste werden entfernt.",
            "La sélection inclut des désinstallations : apps vers la Corbeille, résidus supprimés.",
            "앱 제거가 포함됩니다. 앱은 휴지통으로 이동하고 잔여 파일을 삭제합니다.",
            "La selección incluye desinstalaciones: las apps van a la Papelera y se eliminan restos."
        ))
        add("confirm.caution", all(
            "所选包含「谨慎」项目，删除后可能需要重新下载、登录或丢失本地数据。",
            "Selection includes caution items; you may need to re-download, sign in again, or lose local data.",
            "「注意」項目が含まれます。再ダウンロードや再ログイン、データ損失の可能性があります。",
            "Auswahl enthält Vorsicht-Elemente; erneutes Laden/Anmelden oder Datenverlust möglich.",
            "La sélection contient des éléments « prudence » : retéléchargement, reconnexion ou perte de données possibles.",
            "주의 항목이 포함됩니다. 재다운로드, 재로그인 또는 데이터 손실이 있을 수 있습니다.",
            "Hay elementos de precaución: puede requerir volver a descargar, iniciar sesión o perder datos."
        ))
        add("confirm.footer", all(
            "系统本体不会被删除。", "macOS system files will not be deleted.", "macOS 本体は削除されません。",
            "macOS-Systemdateien werden nicht gelöscht.", "Les fichiers système macOS ne seront pas supprimés.", "macOS 시스템 파일은 삭제되지 않습니다.", "No se eliminarán archivos del sistema de macOS."
        ))
        add("error.title", all(
            "出错了", "Something went wrong", "エラーが発生しました",
            "Ein Fehler ist aufgetreten", "Une erreur est survenue", "오류가 발생했습니다", "Se produjo un error"
        ))

        add("overview.title", all(
            "优化储存空间", "Optimize Storage", "ストレージを最適化",
            "Speicher optimieren", "Optimiser le stockage", "저장 공간 최적화", "Optimizar almacenamiento"
        ))
        add("overview.body", all(
            "对照常见「系统数据」构成扩大扫描：缓存、包管理器、AI 模型、开发者文件、容器/虚拟机、Application Support、沙盒数据、应用卸载与残余等。系统本体不会被删除。",
            "Expanded scan of typical System Data: caches, package managers, AI models, developer files, containers/VMs, Application Support, sandbox data, app uninstall and leftovers. System files are never deleted.",
            "システムデータに多い領域を広くスキャン：キャッシュ、パッケージ、AIモデル、開発者ファイル、コンテナ/VM、Application Support、サンドボックス、アンインストール残骸など。システム本体は削除しません。",
            "Erweiterter Scan typischer Systemdaten: Caches, Paketmanager, KI-Modelle, Entwicklerdateien, Container/VMs, Application Support, Sandbox-Daten, Deinstallation und Reste. Systemdateien bleiben unberührt.",
            "Analyse élargie des Données système : caches, gestionnaires de paquets, modèles IA, fichiers développeur, conteneurs/VM, Application Support, bac à sable, désinstallation et résidus. Le système n’est pas touché.",
            "시스템 데이터의 흔한 영역을 넓게 스캔합니다: 캐시, 패키지 관리자, AI 모델, 개발자 파일, 컨테이너/VM, Application Support, 샌드박스, 앱 제거 및 잔여 파일. 시스템 본체는 삭제하지 않습니다.",
            "Escaneo ampliado de Datos del sistema: cachés, gestores de paquetes, modelos de IA, archivos de desarrollo, contenedores/VM, Application Support, sandbox, desinstalación y restos. No se borran archivos del sistema."
        ))
        add("overview.tips", all(
            "提示", "Tips", "ヒント", "Hinweise", "Conseils", "팁", "Consejos"
        ))
        add("section.empty.title", all(
            "没有发现项目", "No items found", "項目がありません",
            "Keine Elemente gefunden", "Aucun élément trouvé", "항목 없음", "No se encontraron elementos"
        ))
        add("section.empty.body", all(
            "这一类暂时没有可显示的占用。", "Nothing to show in this category yet.", "このカテゴリに表示できる項目はありません。",
            "In dieser Kategorie gibt es derzeit nichts anzuzeigen.", "Rien à afficher dans cette catégorie pour le moment.", "이 범주에 표시할 항목이 없습니다.", "No hay nada que mostrar en esta categoría."
        ))
        add("section.count_bytes", all(
            "%d 项 · %@", "%d items · %@", "%d 件 · %@",
            "%d Elemente · %@", "%d éléments · %@", "%d개 · %@", "%d elementos · %@"
        ))
        add("section.count", all(
            "%d 项", "%d items", "%d 件", "%d Elemente", "%d éléments", "%d개", "%d elementos"
        ))
        add("result.banner", all(
            "已清理 %d 项，释放约 %@", "Cleaned %d items, freed about %@", "%d 件を削除し、約 %@ を解放",
            "%d Elemente bereinigt, etwa %@ freigegeben", "%d éléments nettoyés, environ %@ libérés", "%d개 정리, 약 %@ 확보", "Se limpiaron %d elementos, se liberó aproximadamente %@"
        ))
        add("breakdown.contains", all(
            "包含 %d 项", "Contains %d items", "%d 件を含む",
            "Enthält %d Elemente", "Contient %d éléments", "%d개 포함", "Contiene %d elementos"
        ))
        add("breakdown.more", all(
            "还有 %d 项…", "%d more…", "ほか %d 件…",
            "Weitere %d…", "%d de plus…", "%d개 더…", "%d más…"
        ))
        add("snapshots.list", all(
            "快照列表 (%d)", "Snapshots (%d)", "スナップショット (%d)",
            "Snapshots (%d)", "Instantanés (%d)", "스냅샷 (%d)", "Instantáneas (%d)"
        ))

        // Sections
        add("section.caches", all("缓存", "Caches", "キャッシュ", "Caches", "Caches", "캐시", "Cachés"))
        add("section.containers", all("沙盒应用数据", "Sandbox App Data", "サンドボックスアプリデータ", "Sandbox-App-Daten", "Données d’apps en bac à sable", "샌드박스 앱 데이터", "Datos de apps en sandbox"))
        add("section.appData", all("应用支持数据", "Application Support", "アプリケーションサポート", "Application Support", "Application Support", "Application Support", "Application Support"))
        add("section.packageTools", all("包管理器缓存", "Package Manager Caches", "パッケージマネージャキャッシュ", "Paketmanager-Caches", "Caches des gestionnaires de paquets", "패키지 관리자 캐시", "Cachés de gestores de paquetes"))
        add("section.aiModels", all("AI 模型", "AI Models", "AIモデル", "KI-Modelle", "Modèles IA", "AI 모델", "Modelos de IA"))
        add("section.virtualization", all("容器与虚拟机", "Containers & VMs", "コンテナと仮想マシン", "Container & VMs", "Conteneurs et VM", "컨테이너 및 VM", "Contenedores y VM"))
        add("section.logsAndTemp", all("日志与临时文件", "Logs & Temp Files", "ログと一時ファイル", "Protokolle & Temp-Dateien", "Journaux et fichiers temporaires", "로그 및 임시 파일", "Registros y temporales"))
        add("section.developer", all("开发者文件", "Developer Files", "開発者ファイル", "Entwicklerdateien", "Fichiers développeur", "개발자 파일", "Archivos de desarrollador"))
        add("section.applications", all("应用程序", "Applications", "アプリケーション", "Programme", "Applications", "애플리케이션", "Aplicaciones"))
        add("section.leftovers", all("卸载残余", "Uninstall Leftovers", "アンインストール残骸", "Deinstallationsreste", "Résidus de désinstallation", "제거 잔여물", "Restos de desinstalación"))
        add("section.backups", all("备份与快照", "Backups & Snapshots", "バックアップとスナップショット", "Backups & Snapshots", "Sauvegardes et instantanés", "백업 및 스냅샷", "Copias y instantáneas"))
        add("section.trash", all("废纸篓", "Trash", "ゴミ箱", "Papierkorb", "Corbeille", "휴지통", "Papelera"))
        add("section.reference", all("占用参考", "Size Reference", "容量の参考", "Größenreferenz", "Référence de taille", "용량 참고", "Referencia de tamaño"))

        add("section.bundle.caches", all("较小的缓存", "Smaller caches", "小さなキャッシュ", "Kleinere Caches", "Caches plus petits", "작은 캐시", "Cachés pequeños"))
        add("section.bundle.containers", all("较小的沙盒数据", "Smaller sandbox data", "小さなサンドボックスデータ", "Kleinere Sandbox-Daten", "Données sandbox plus petites", "작은 샌드박스 데이터", "Datos sandbox pequeños"))
        add("section.bundle.appData", all("较小的应用支持数据", "Smaller app support data", "小さなサポートデータ", "Kleinere App-Support-Daten", "Données Support plus petites", "작은 앱 지원 데이터", "Datos de soporte pequeños"))
        add("section.bundle.packageTools", all("较小的包缓存", "Smaller package caches", "小さなパッケージキャッシュ", "Kleinere Paketcaches", "Caches de paquets plus petits", "작은 패키지 캐시", "Cachés de paquetes pequeños"))
        add("section.bundle.aiModels", all("较小的模型缓存", "Smaller model caches", "小さなモデルキャッシュ", "Kleinere Modellcaches", "Caches de modèles plus petits", "작은 모델 캐시", "Cachés de modelos pequeños"))
        add("section.bundle.virtualization", all("较小的虚拟化数据", "Smaller VM data", "小さな仮想化データ", "Kleinere Virtualisierungsdaten", "Données de virtualisation plus petites", "작은 가상화 데이터", "Datos de virtualización pequeños"))
        add("section.bundle.logsAndTemp", all("较小的日志", "Smaller logs", "小さなログ", "Kleinere Protokolle", "Journaux plus petits", "작은 로그", "Registros pequeños"))
        add("section.bundle.developer", all("较小的开发者缓存", "Smaller developer caches", "小さな開発者キャッシュ", "Kleinere Entwicklercaches", "Caches développeur plus petits", "작은 개발자 캐시", "Cachés de desarrollador pequeños"))
        add("section.bundle.applications", all("较小的应用", "Smaller apps", "小さなアプリ", "Kleinere Apps", "Applications plus petites", "작은 앱", "Apps pequeñas"))
        add("section.bundle.leftovers", all("较小的残余", "Smaller leftovers", "小さな残骸", "Kleinere Reste", "Résidus plus petits", "작은 잔여물", "Restos pequeños"))
        add("section.bundle.generic", all("较小的项目", "Smaller items", "小さな項目", "Kleinere Elemente", "Éléments plus petits", "작은 항목", "Elementos pequeños"))

        add("risk.safe", all("安全", "Safe", "安全", "Sicher", "Sûr", "안전", "Seguro"))
        add("risk.caution", all("谨慎", "Caution", "注意", "Vorsicht", "Prudence", "주의", "Precaución"))
        add("risk.info", all("仅查看", "View Only", "表示のみ", "Nur Ansicht", "Lecture seule", "보기 전용", "Solo ver"))

        // Scan / gap
        add("scan.gap_note", all(
            "系统设置中的「系统数据」常含：本工具可见的可清理项（约 %@）、其他用户数据、可清除空间估算、受保护系统路径，以及未授予「完全磁盘访问权限」时无法统计的目录。两边数字通常不会完全一致。",
            "System Settings “System Data” often includes: cleanable items visible here (about %@), other users’ data, purgeable estimates, protected system paths, and folders unreadable without Full Disk Access. Totals usually won’t match exactly.",
            "システム設定の「システムデータ」には、ここで見える削除可能項目（約 %@）、他のユーザーデータ、消去可能領域の見積もり、保護されたパス、フルディスクアクセスなしでは読めないフォルダが含まれます。数値は通常一致しません。",
            "„Systemdaten“ in den Systemeinstellungen enthalten oft: hier sichtbare bereinigbare Elemente (etwa %@), Daten anderer Benutzer, schätzungsweise freigebbaren Speicher, geschützte Systempfade und ohne Vollzugriff unlesbare Ordner. Die Summen stimmen meist nicht genau überein.",
            "Les « Données système » incluent souvent : les éléments nettoyables visibles ici (environ %@), les données d’autres utilisateurs, l’espace purgable estimé, les chemins protégés et les dossiers illisibles sans Accès complet au disque. Les totaux diffèrent souvent.",
            "시스템 설정의 “시스템 데이터”에는 여기서 보이는 정리 가능 항목(약 %@), 다른 사용자 데이터, 제거 가능 공간 추정, 보호된 경로, 전체 디스크 접근 없이 읽을 수 없는 폴더가 포함됩니다. 수치가 정확히 일치하지 않는 것이 보통입니다.",
            "“Datos del sistema” suele incluir: elementos limpiables visibles aquí (aprox. %@), datos de otros usuarios, espacio liberable estimado, rutas protegidas y carpetas ilegibles sin Acceso completo al disco. Los totales rara vez coinciden exactamente."
        ))

        // Common scan summaries
        add("scan.user_cache", all("用户缓存，删除后应用会按需重建", "User caches; apps rebuild them as needed", "ユーザーキャッシュ。必要に応じて再生成されます", "Benutzer-Caches; Apps bauen sie bei Bedarf neu auf", "Caches utilisateur ; les apps les recréent au besoin", "사용자 캐시. 앱이 필요 시 다시 만듭니다", "Cachés de usuario; las apps los recrean si hace falta"))
        add("scan.tool_cache_safe", all("工具缓存，可安全删除后重新下载", "Tool cache; safe to delete and re-download", "ツールキャッシュ。削除後に再ダウンロード可能", "Tool-Cache; sicher löschbar und erneut ladbar", "Cache d’outil ; suppression sûre, retéléchargement possible", "도구 캐시. 삭제 후 다시 받을 수 있음", "Caché de herramientas; seguro borrar y volver a descargar"))
        add("scan.dot_cache", all("用户 .cache 目录内容", "Contents of the user .cache directory", "ユーザーの .cache ディレクトリ", "Inhalt des Benutzer-.cache-Ordners", "Contenu du dossier .cache utilisateur", "사용자 .cache 디렉터리 내용", "Contenido del directorio .cache del usuario"))
        add("scan.system_caches", all("系统共享缓存；部分子项可能无权限删除", "Shared system caches; some items may deny deletion", "システム共有キャッシュ。一部は削除権限がない場合あり", "Geteilte Systemcaches; Löschen kann scheitern", "Caches système partagés ; certaines suppressions peuvent échouer", "시스템 공유 캐시. 일부는 삭제 권한이 없을 수 있음", "Cachés del sistema; algunos pueden denegar el borrado"))
        add("scan.container_cache", all("沙盒应用缓存", "Sandbox app cache", "サンドボックスアプリのキャッシュ", "Sandbox-App-Cache", "Cache d’app en bac à sable", "샌드박스 앱 캐시", "Caché de app en sandbox"))
        add("scan.small_container_caches", all("小于 %@ 的应用缓存合并项", "Merged app caches smaller than %@", "%@ 未満のアプリキャッシュをまとめた項目", "Zusammengeführte App-Caches kleiner als %@", "Caches d’apps fusionnés de moins de %@", "%@ 미만 앱 캐시 합침", "Cachés de apps fusionados menores que %@"))
        add("scan.package_cache", all("开发工具包缓存，删除后使用时会重新下载", "Dev package cache; re-downloaded when needed", "開発パッケージキャッシュ。必要時に再取得", "Entwickler-Paketcache; wird bei Bedarf neu geladen", "Cache de paquets ; retéléchargé si besoin", "개발 패키지 캐시. 필요 시 다시 받음", "Caché de paquetes; se vuelve a descargar al usarlo"))
        add("scan.ai_safe", all("可重新下载的模型缓存", "Re-downloadable model cache", "再ダウンロード可能なモデルキャッシュ", "Erneut ladbarer Modellcache", "Cache de modèles retéléchargeable", "다시 받을 수 있는 모델 캐시", "Caché de modelos redescargable"))
        add("scan.ai_caution", all("本地 AI 模型文件，删除后需重新拉取", "Local AI model files; must be pulled again after deletion", "ローカルAIモデル。削除後は再取得が必要", "Lokale KI-Modelle; nach dem Löschen erneut laden", "Modèles IA locaux ; à retélécharger après suppression", "로컬 AI 모델. 삭제 후 다시 받아야 함", "Modelos de IA locales; hay que volver a descargarlos"))
        add("scan.vm_caution", all("容器/虚拟机数据；删除会导致镜像与卷丢失", "Container/VM data; deleting removes images and volumes", "コンテナ/VMデータ。削除するとイメージとボリュームが失われます", "Container-/VM-Daten; Löschen entfernt Images und Volumes", "Données conteneur/VM ; la suppression efface images et volumes", "컨테이너/VM 데이터. 삭제 시 이미지와 볼륨 손실", "Datos de contenedor/VM; borrar elimina imágenes y volúmenes"))
        add("scan.docker_raw", all("建议优先在 Docker 内执行 prune；直接删除会清空全部镜像与卷", "Prefer docker prune first; deleting this wipes all images and volumes", "先に docker prune を推奨。直接削除すると全イメージ/ボリュームが消えます", "Zuerst docker prune nutzen; direktes Löschen leert Images/Volumes", "Préférez docker prune ; supprimer ceci efface images et volumes", "먼저 docker prune 권장. 직접 삭제 시 이미지/볼륨 전부 삭제", "Prefiera docker prune; borrar esto vacía imágenes y volúmenes"))
        add("scan.container_data", all("含聊天记录/登录态等，删除约等于重置该 App", "Includes chats/login state; deleting roughly resets the app", "チャットやログイン状態を含み、削除はアプリ初期化に近い", "Enthält Chats/Login; Löschen setzt die App praktisch zurück", "Inclut chats/session ; supprimer revient à réinitialiser l’app", "채팅/로그인 상태 포함. 삭제는 앱 초기화에 가깝습니다", "Incluye chats/sesión; borrar casi reinicia la app"))
        add("scan.app_support", all("Application Support 数据；删除前请确认 App 不需要", "Application Support data; confirm the app does not need it", "Application Support データ。削除前に不要か確認", "Application-Support-Daten; vor dem Löschen prüfen", "Données Application Support ; vérifiez avant suppression", "Application Support 데이터. 삭제 전 확인", "Datos de Application Support; confirme antes de borrar"))
        add("scan.user_logs", all("用户日志文件", "User log files", "ユーザーログファイル", "Benutzer-Protokolldateien", "Fichiers journaux utilisateur", "사용자 로그 파일", "Archivos de registro del usuario"))
        add("scan.temp", all("系统临时目录（当前用户）", "System temp directory (current user)", "システムの一時ディレクトリ（現在のユーザー）", "System-Temp-Verzeichnis (aktueller Benutzer)", "Répertoire temporaire système (utilisateur actuel)", "시스템 임시 디렉터리(현재 사용자)", "Directorio temporal del sistema (usuario actual)"))
        add("scan.var_folders", all("系统与 App 临时文件；部分删除可能需要权限，重启后也会回收", "System/app temp files; some need permission; reboot may reclaim", "システム/アプリの一時ファイル。権限が必要な場合あり。再起動で回収されることも", "System-/App-Tempdateien; ggf. Rechte nötig; Neustart kann freigeben", "Fichiers temporaires système/apps ; permissions parfois requises", "시스템/앱 임시 파일. 권한 필요할 수 있음. 재부팅 시 회수되기도 함", "Temporales del sistema/apps; puede requerir permisos; un reinicio puede liberarlos"))
        add("scan.derived", all("构建产物，可安全删除，下次编译会重建", "Build products; safe to delete, rebuilt on next compile", "ビルド成果物。安全に削除でき、次回ビルドで再生成", "Build-Produkte; sicher löschbar, werden neu erzeugt", "Produits de build ; suppression sûre, recréés à la compilation", "빌드 산출물. 안전하게 삭제 가능, 다음 빌드 시 재생성", "Productos de compilación; seguro borrar, se regeneran"))
        add("scan.archives", all("归档包；删除后无法再从本地导出旧版本", "Archives; deleting prevents exporting old builds locally", "アーカイブ。削除すると古いビルドをローカルから書き出せません", "Archive; nach dem Löschen keine lokalen Alt-Builds mehr", "Archives ; plus d’export local des anciennes builds", "아카이브. 삭제 후 로컬에서 이전 빌드 내보내기 불가", "Archivos; al borrar no podrá exportar builds antiguos"))
        add("scan.device_support", all("旧设备调试符号，可删后按需下载", "Old device debug symbols; re-download when needed", "古いデバイスのデバッグ記号。必要時に再ダウンロード", "Alte Geräte-Debugsymbole; bei Bedarf erneut laden", "Anciens symboles de débogage ; retéléchargeables", "이전 기기 디버그 심볼. 필요 시 다시 다운로드", "Símbolos de depuración antiguos; se pueden volver a descargar"))
        add("scan.sim_cache", all("CoreSimulator 缓存", "CoreSimulator caches", "CoreSimulator キャッシュ", "CoreSimulator-Caches", "Caches CoreSimulator", "CoreSimulator 캐시", "Cachés de CoreSimulator"))
        add("scan.sim_unavailable", all("通过 simctl 删除 unavailable 设备", "Delete unavailable devices via simctl", "simctl で unavailable デバイスを削除", "Nicht verfügbare Geräte per simctl löschen", "Supprimer les appareils unavailable via simctl", "simctl로 unavailable 기기 삭제", "Eliminar dispositivos unavailable con simctl"))
        add("scan.sim_unavailable_count", all("将清理不可用设备", "Will clean unavailable devices", "利用不可デバイスを削除します", "Entfernt nicht verfügbare Geräte", "Nettoiera les appareils indisponibles", "사용 불가 기기를 정리합니다", "Limpiará dispositivos no disponibles"))
        add("scan.android_sdk", all("SDK/模拟器组件；删除后需在 Android Studio 中重新下载", "SDK/emulator components; re-download in Android Studio", "SDK/エミュレータ。Android Studio で再ダウンロードが必要", "SDK/Emulator-Komponenten; in Android Studio neu laden", "Composants SDK/émulateur ; à retélécharger dans Android Studio", "SDK/에뮬레이터 구성 요소. Android Studio에서 다시 받아야 함", "Componentes SDK/emulador; vuelva a descargarlos en Android Studio"))
        add("scan.android_home", all("AVD 与 Android 工具数据", "AVD and Android tool data", "AVD と Android ツールデータ", "AVD- und Android-Tool-Daten", "Données AVD et outils Android", "AVD 및 Android 도구 데이터", "Datos de AVD y herramientas Android"))
        add("scan.rustup", all("Rust 工具链与 target；删除后需重新安装", "Rust toolchain/targets; reinstall after deletion", "Rust ツールチェーン。削除後は再インストール", "Rust-Toolchain/Targets; nach dem Löschen neu installieren", "Toolchain Rust ; réinstallation requise après suppression", "Rust 툴체인/타깃. 삭제 후 재설치 필요", "Toolchain Rust; reinstale tras borrar"))
        add("scan.app_protected", all("系统保护应用，不可从此处卸载", "Protected system app; cannot uninstall here", "保護されたシステムアプリ。ここではアンインストール不可", "Geschützte System-App; Deinstallation hier nicht möglich", "App système protégée ; désinstallation impossible ici", "보호된 시스템 앱. 여기서 제거할 수 없음", "App del sistema protegida; no se puede desinstalar aquí"))
        add("scan.app_with_leftovers", all("卸载 App 并清理约 %@ 残余", "Uninstall app and clean about %@ leftovers", "アプリを削除し、約 %@ の残骸を掃除", "App deinstallieren und etwa %@ Reste bereinigen", "Désinstaller l’app et nettoyer environ %@ de résidus", "앱 제거 및 약 %@ 잔여 정리", "Desinstalar la app y limpiar unos %@ de restos"))
        add("scan.app_uninstall", all("卸载将把应用移入废纸篓", "Uninstall moves the app to Trash", "アンインストールでアプリをゴミ箱へ移動", "Deinstallation legt die App in den Papierkorb", "La désinstallation envoie l’app à la Corbeille", "제거 시 앱이 휴지통으로 이동", "Desinstalar mueve la app a la Papelera"))
        add("scan.leftover_count", all("含 %d 处残余", "Includes %d leftover locations", "残骸場所 %d 件", "Enthält %d Restpfade", "Inclut %d emplacements de résidus", "잔여 위치 %d곳 포함", "Incluye %d ubicaciones de restos"))
        add("scan.leftover", all("未找到对应已安装应用，可能是卸载残留", "No matching installed app; likely uninstall leftovers", "対応アプリが見つかりません。アンインストール残骸の可能性", "Keine passende App; vermutlich Deinstallationsreste", "Aucune app correspondante ; résidus probables", "설치된 앱을 찾지 못함. 제거 잔여물일 수 있음", "No hay app instalada coincidente; probablemente restos"))
        add("scan.snapshots", all("本地快照会占用「系统数据」空间", "Local snapshots can inflate System Data", "ローカルスナップショットはシステムデータを増やします", "Lokale Snapshots können Systemdaten aufblähen", "Les instantanés locaux peuvent gonfler les Données système", "로컬 스냅샷이 시스템 데이터를 키울 수 있음", "Las instantáneas locales pueden inflar Datos del sistema"))
        add("scan.snapshot_count", all("%d 个快照", "%d snapshots", "スナップショット %d 件", "%d Snapshots", "%d instantanés", "스냅샷 %d개", "%d instantáneas"))
        add("scan.ios_backup", all("设备备份；删除前请确认不再需要", "Device backups; confirm before deleting", "デバイスバックアップ。削除前に不要か確認", "Geräte-Backups; vor dem Löschen bestätigen", "Sauvegardes d’appareils ; confirmez avant suppression", "기기 백업. 삭제 전 확인", "Copias del dispositivo; confirme antes de borrar"))
        add("scan.trash", all("清空当前用户废纸篓", "Empty the current user’s Trash", "現在のユーザーのゴミ箱を空にする", "Papierkorb des aktuellen Benutzers leeren", "Vider la Corbeille de l’utilisateur actuel", "현재 사용자 휴지통 비우기", "Vaciar la Papelera del usuario actual"))
        add("scan.shared", all("公共目录数据（常被算进系统数据/其他）；删除请谨慎", "Shared folder data (often counted as System Data/Other); delete with care", "共有フォルダデータ（システムデータ等に計上されがち）。削除は慎重に", "Shared-Ordnerdaten (oft Systemdaten/Sonstiges); vorsichtig löschen", "Données Shared (souvent Données système/Autres) ; prudence", "공유 폴더 데이터(시스템 데이터 등으로 집계). 신중히 삭제", "Datos de Shared (a menudo Datos del sistema/Otros); borre con cuidado"))
        add("scan.vm_files", all("由系统管理，重启后通常会收缩；请勿手动删除", "Managed by macOS; usually shrinks after reboot; do not delete manually", "システム管理。再起動後に縮小しがち。手動削除しないでください", "Von macOS verwaltet; schrumpft oft nach Neustart; nicht manuell löschen", "Géré par macOS ; diminue souvent après redémarrage ; ne pas supprimer", "macOS가 관리. 재부팅 후 줄어드는 편. 수동 삭제 금지", "Gestionado por macOS; suele reducirse tras reiniciar; no borrar manualmente"))
        add("scan.purgeable", all("系统标记为可清除的空间，不等于本工具立刻可删文件", "Space macOS marks purgeable; not the same as files this tool can delete now", "システムが消去可能と示す領域。本ツールが即削除できるファイルとは限りません", "Als freigebbar markierter Speicher; nicht gleich sofort löschbaren Dateien", "Espace marqué purgable ; pas identique aux fichiers supprimables ici", "시스템이 제거 가능으로 표시한 공간. 지금 바로 지울 파일과 같지 않음", "Espacio marcado como liberable; no es lo mismo que archivos borrables ahora"))
        add("scan.other_user", all("其他用户主目录；需切换用户或管理员权限处理", "Another user’s home; switch user or use admin rights", "他のユーザーのホーム。切り替えまたは管理者権限が必要", "Home eines anderen Benutzers; Benutzerwechsel oder Adminrechte nötig", "Dossier d’un autre utilisateur ; changez d’utilisateur ou droits admin", "다른 사용자 홈. 사용자 전환 또는 관리자 권한 필요", "Carpeta de otro usuario; cambie de usuario o use permisos de admin"))
        add("scan.small_merge", all("小于 %@ 의 项目合并", "Merged items smaller than %@", "%@ 未満の項目をまとめたもの", "Zusammengeführte Elemente kleiner als %@", "Éléments fusionnés de moins de %@", "%@ 미만 항목 합침", "Elementos fusionados menores que %@"))
        // Fix typo - I mixed Korean into Chinese for small_merge. Fix below by overwriting.
        add("scan.bundle_count", all("共 %d 个应用", "%d apps total", "アプリ %d 個", "%d Apps gesamt", "%d apps au total", "앱 %d개", "%d apps en total"))
        add("scan.warn_permission", all("部分路径无权限：%@", "Permission denied for some paths: %@", "一部パスに権限がありません：%@", "Keine Berechtigung für einige Pfade: %@", "Permission refusée pour certains chemins : %@", "일부 경로 권한 없음: %@", "Permiso denegado en algunas rutas: %@"))
        add("scan.warn_system_caches", all("系统缓存 /Library/Caches 可能需要管理员或完全磁盘访问权限", "/Library/Caches may need admin or Full Disk Access", "/Library/Caches には管理者またはフルディスクアクセスが必要な場合あり", "/Library/Caches benötigt ggf. Admin- oder Vollzugriff", "/Library/Caches peut exiger admin ou Accès complet au disque", "/Library/Caches는 관리자 또는 전체 디스크 접근이 필요할 수 있음", "/Library/Caches puede requerir admin o Acceso completo al disco"))
        add("clean.uninstalled", all("已卸载 %@，残余文件已尝试清理", "Uninstalled %@; attempted leftover cleanup", "%@ をアンインストールし、残骸の削除を試行", "%@ deinstalliert; Restbereinigung versucht", "%@ désinstallé ; nettoyage des résidus tenté", "%@ 제거됨. 잔여 정리 시도", "%@ desinstalado; se intentó limpiar restos"))
        add("clean.deferred", all("%@：操作已执行，空间可能稍后释放", "%@: done; space may free later", "%@：完了。空き容量は後で反映される場合があります", "%@: erledigt; Speicher ggf. später frei", "%@ : terminé ; l’espace peut se libérer plus tard", "%@: 완료. 공간은 나중에 반영될 수 있음", "%@: listo; el espacio puede liberarse después"))
        add("clean.no_app_path", all("找不到应用路径", "App path not found", "アプリのパスが見つかりません", "App-Pfad nicht gefunden", "Chemin de l’app introuvable", "앱 경로를 찾을 수 없음", "No se encontró la ruta de la app"))
        add("clean.trash_pending", all(
            "应用已移入废纸篓。清空废纸篓后才会真正释放这部分空间。",
            "The app was moved to Trash. Empty Trash to actually reclaim that space.",
            "アプリはゴミ箱へ移動しました。容量を空けるにはゴミ箱を空にしてください。",
            "Die App liegt im Papierkorb. Erst nach dem Leeren wird Speicher frei.",
            "L’app est dans la Corbeille. Videz-la pour libérer réellement l’espace.",
            "앱이 휴지통으로 이동했습니다. 공간을 확보하려면 휴지통을 비우세요.",
            "La app se movió a la Papelera. Vacíala para liberar ese espacio."
        ))
        add("clean.admin_failed", all(
            "需要管理员权限才能删除该系统路径",
            "Administrator permission is required to delete this system path",
            "このシステムパスの削除には管理者権限が必要です",
            "Zum Löschen dieses Systempfads sind Administratorrechte nötig",
            "Des droits administrateur sont requis pour supprimer ce chemin système",
            "이 시스템 경로를 삭제하려면 관리자 권한이 필요합니다",
            "Se necesitan permisos de administrador para borrar esta ruta del sistema"
        ))
        add("scan.system_data_note", all(
            "「系统数据」不只包含可删缓存。本机常见大户包括：模拟器 dyld 缓存、Cursor 等应用的数据库/聊天记录、微信文件、Android SDK、Homebrew，以及系统保护目录。能清的会标成安全/谨慎；用户数据和系统文件不会被当成垃圾默认删除。",
            "System Data is not only junk caches. Typical large items include simulator dyld caches, app databases/chat files, Android SDKs, Homebrew, and protected system folders. Cleanable items are marked Safe/Caution; user data and system files are not deleted by default.",
            "「システムデータ」は削除可能なキャッシュだけではありません。シミュレータの dyld キャッシュ、アプリのDB/チャット、Android SDK、Homebrew、保護されたシステム領域などが含まれます。削除できる項目は安全/注意で表示し、ユーザーデータやシステムファイルは既定では削除しません。",
            "„Systemdaten“ sind nicht nur löschbare Caches. Große Posten sind oft Simulator-dyld-Caches, App-Datenbanken/Chats, Android-SDKs, Homebrew und geschützte Systemordner. Bereinigbares ist als Sicher/Vorsicht markiert; Benutzer- und Systemdaten werden nicht standardmäßig gelöscht.",
            "Les « Données système » ne sont pas que des caches. On y trouve souvent les caches dyld du simulateur, bases/chats d’apps, SDK Android, Homebrew et dossiers système protégés. Les éléments nettoyables sont marqués Sûr/Prudence ; les données utilisateur et système ne sont pas supprimées par défaut.",
            "“시스템 데이터”는 삭제 가능한 캐시만이 아닙니다. 시뮬레이터 dyld 캐시, 앱 DB/채팅, Android SDK, Homebrew, 보호된 시스템 폴더가 포함됩니다. 정리 가능 항목은 안전/주의로 표시되며, 사용자 데이터와 시스템 파일은 기본 삭제되지 않습니다.",
            "“Datos del sistema” no son solo cachés. Suele incluir cachés dyld del simulador, bases/chats de apps, SDK de Android, Homebrew y carpetas protegidas. Lo limpiable se marca Seguro/Precaución; no se borran por defecto datos de usuario ni del sistema."
        ))
        add("scan.sim_dyld", all(
            "Xcode 模拟器 dyld 共享缓存，常被计入系统数据；删除后首次启动模拟器会重建，可能需要管理员密码",
            "Xcode simulator dyld shared cache, often counted as System Data; rebuilt on next simulator launch and may need an admin password",
            "Xcodeシミュレータの dyld 共有キャッシュ。システムデータに計上されがちで、次回起動時に再生成されます。管理者パスワードが必要な場合があります",
            "Gemeinsamer dyld-Cache des Xcode-Simulators, oft als Systemdaten gezählt; wird beim nächsten Start neu erzeugt und kann ein Admin-Passwort erfordern",
            "Cache dyld partagé du simulateur Xcode, souvent classé en Données système ; reconstruit au prochain lancement, mot de passe admin parfois requis",
            "Xcode 시뮬레이터 dyld 공유 캐시. 시스템 데이터로 잡히는 경우가 많고, 다음 실행 시 재생성되며 관리자 암호가 필요할 수 있습니다",
            "Caché dyld compartida del simulador de Xcode, a menudo contada como Datos del sistema; se regenera al abrir el simulador y puede pedir contraseña de admin"
        ))
        add("scan.editor_cache", all(
            "编辑器界面缓存与日志，可安全删除",
            "Editor UI caches and logs; safe to delete",
            "エディタのUIキャッシュとログ。安全に削除できます",
            "Editor-UI-Caches und Protokolle; sicher löschbar",
            "Caches d’interface et journaux de l’éditeur ; suppression sûre",
            "편집기 UI 캐시와 로그. 안전하게 삭제 가능",
            "Cachés de interfaz y registros del editor; seguro borrar"
        ))
        add("scan.editor_db", all(
            "编辑器状态数据库异常膨胀。删除前请先退出该应用；会丢失本地聊天/界面状态",
            "Editor state database is unusually large. Quit the app first; local chats/UI state will be lost",
            "エディタ状態DBが異常に肥大化しています。削除前にアプリを終了してください。ローカルのチャット/UI状態が失われます",
            "Editor-Zustandsdatenbank ist ungewöhnlich groß. App vorher beenden; lokale Chats/UI-Zustand gehen verloren",
            "La base d’état de l’éditeur est anormalement volumineuse. Quittez l’app d’abord ; chats/état local seront perdus",
            "편집기 상태 DB가 비정상적으로 큽니다. 삭제 전 앱을 종료하세요. 로컬 채팅/UI 상태가 사라집니다",
            "La base de estado del editor es anormalmente grande. Cierra la app antes; se perderán chats/estado local"
        ))
        add("scan.editor_db_backup", all(
            "编辑器数据库备份文件，确认不需要恢复后可删",
            "Editor database backup; delete only if you do not need to restore it",
            "エディタDBのバックアップ。復元が不要な場合のみ削除",
            "Sicherung der Editor-Datenbank; nur löschen, wenn keine Wiederherstellung nötig ist",
            "Sauvegarde de la base de l’éditeur ; supprimer seulement si aucune restauration n’est nécessaire",
            "편집기 DB 백업. 복원이 필요 없을 때만 삭제",
            "Copia de la base del editor; bórrala solo si no necesitas restaurarla"
        ))
        add("item.system_caches", all("系统级缓存 /Library/Caches", "System caches /Library/Caches", "システムキャッシュ /Library/Caches", "Systemcaches /Library/Caches", "Caches système /Library/Caches", "시스템 캐시 /Library/Caches", "Cachés del sistema /Library/Caches"))
        add("item.named_cache", all("%@ 缓存", "%@ cache", "%@ のキャッシュ", "%@-Cache", "Cache %@", "%@ 캐시", "Caché de %@"))
        add("item.small_sandbox_caches", all("较小的沙盒缓存", "Smaller sandbox caches", "小さなサンドボックスキャッシュ", "Kleinere Sandbox-Caches", "Caches sandbox plus petits", "작은 샌드박스 캐시", "Cachés sandbox pequeños"))
        add("item.npm", all("npm 包缓存", "npm cache", "npm キャッシュ", "npm-Cache", "Cache npm", "npm 캐시", "Caché de npm"))
        add("item.pnpm", all("pnpm store", "pnpm store", "pnpm store", "pnpm store", "pnpm store", "pnpm store", "almacén pnpm"))
        add("item.yarn", all("Yarn 缓存", "Yarn cache", "Yarn キャッシュ", "Yarn-Cache", "Cache Yarn", "Yarn 캐시", "Caché de Yarn"))
        add("item.gradle", all("Gradle 缓存", "Gradle cache", "Gradle キャッシュ", "Gradle-Cache", "Cache Gradle", "Gradle 캐시", "Caché de Gradle"))
        add("item.cargo", all("Cargo registry 缓存", "Cargo registry cache", "Cargo registry キャッシュ", "Cargo-Registry-Cache", "Cache du registre Cargo", "Cargo registry 캐시", "Caché del registro Cargo"))
        add("item.pub", all("Dart/Flutter pub 缓存", "Dart/Flutter pub cache", "Dart/Flutter pub キャッシュ", "Dart/Flutter-pub-Cache", "Cache pub Dart/Flutter", "Dart/Flutter pub 캐시", "Caché pub de Dart/Flutter"))
        add("item.brew", all("Homebrew 缓存", "Homebrew cache", "Homebrew キャッシュ", "Homebrew-Cache", "Cache Homebrew", "Homebrew 캐시", "Caché de Homebrew"))
        add("item.cocoapods", all("CocoaPods 缓存", "CocoaPods cache", "CocoaPods キャッシュ", "CocoaPods-Cache", "Cache CocoaPods", "CocoaPods 캐시", "Caché de CocoaPods"))
        add("item.swiftpm", all("SwiftPM 缓存", "SwiftPM cache", "SwiftPM キャッシュ", "SwiftPM-Cache", "Cache SwiftPM", "SwiftPM 캐시", "Caché de SwiftPM"))
        add("item.pip", all("pip 缓存", "pip cache", "pip キャッシュ", "pip-Cache", "Cache pip", "pip 캐시", "Caché de pip"))
        add("item.ollama", all("Ollama 模型与数据", "Ollama models and data", "Ollama モデルとデータ", "Ollama-Modelle und Daten", "Modèles et données Ollama", "Ollama 모델 및 데이터", "Modelos y datos de Ollama"))
        add("item.lmstudio", all("LM Studio 模型", "LM Studio models", "LM Studio モデル", "LM-Studio-Modelle", "Modèles LM Studio", "LM Studio 모델", "Modelos de LM Studio"))
        add("item.huggingface", all("Hugging Face 模型缓存", "Hugging Face model cache", "Hugging Face モデルキャッシュ", "Hugging-Face-Modellcache", "Cache de modèles Hugging Face", "Hugging Face 모델 캐시", "Caché de modelos Hugging Face"))
        add("item.modelscope", all("ModelScope 缓存", "ModelScope cache", "ModelScope キャッシュ", "ModelScope-Cache", "Cache ModelScope", "ModelScope 캐시", "Caché de ModelScope"))
        add("item.colima", all("Colima 虚拟机数据", "Colima VM data", "Colima 仮想マシンデータ", "Colima-VM-Daten", "Données VM Colima", "Colima VM 데이터", "Datos de VM Colima"))
        add("item.docker_home", all("Docker 配置与数据", "Docker config and data", "Docker 設定とデータ", "Docker-Konfiguration und Daten", "Config et données Docker", "Docker 구성 및 데이터", "Configuración y datos de Docker"))
        add("item.orbstack", all("OrbStack 数据", "OrbStack data", "OrbStack データ", "OrbStack-Daten", "Données OrbStack", "OrbStack 데이터", "Datos de OrbStack"))
        add("item.docker_raw", all("Docker Desktop 磁盘镜像", "Docker Desktop disk image", "Docker Desktop ディスクイメージ", "Docker-Desktop-Disk-Image", "Image disque Docker Desktop", "Docker Desktop 디스크 이미지", "Imagen de disco de Docker Desktop"))
        add("item.sandbox_data", all("%@ 沙盒数据", "%@ sandbox data", "%@ のサンドボックスデータ", "%@-Sandbox-Daten", "Données sandbox %@", "%@ 샌드박스 데이터", "Datos sandbox de %@"))
        add("item.app_data", all("%@ 应用数据", "%@ app data", "%@ のアプリデータ", "%@-App-Daten", "Données d’app %@", "%@ 앱 데이터", "Datos de app %@"))
        add("item.temp", all("临时文件", "Temporary files", "一時ファイル", "Temporäre Dateien", "Fichiers temporaires", "임시 파일", "Archivos temporales"))
        add("item.var_folders", all("系统临时目录 /var/folders", "System temp /var/folders", "システム一時領域 /var/folders", "System-Temp /var/folders", "Temp système /var/folders", "시스템 임시 /var/folders", "Temp del sistema /var/folders"))
        add("item.sim_cache", all("模拟器缓存", "Simulator caches", "シミュレータキャッシュ", "Simulator-Caches", "Caches du simulateur", "시뮬레이터 캐시", "Cachés del simulador"))
        add("item.sim_unavailable", all("不可用模拟器数据", "Unavailable simulator data", "利用不可シミュレータデータ", "Nicht verfügbare Simulatordaten", "Données de simulateur indisponibles", "사용 불가 시뮬레이터 데이터", "Datos de simulador no disponibles"))
        add("item.sim_dyld", all("系统模拟器 dyld 缓存", "System simulator dyld cache", "システムシミュレータ dyld キャッシュ", "System-Simulator-dyld-Cache", "Cache dyld du simulateur système", "시스템 시뮬레이터 dyld 캐시", "Caché dyld del simulador del sistema"))
        add("item.android_sdk", all("Android SDK", "Android SDK", "Android SDK", "Android SDK", "SDK Android", "Android SDK", "SDK de Android"))
        add("item.android_home", all("Android 用户数据 (.android)", "Android user data (.android)", "Android ユーザーデータ (.android)", "Android-Benutzerdaten (.android)", "Données utilisateur Android (.android)", "Android 사용자 데이터 (.android)", "Datos de usuario Android (.android)"))
        add("item.rustup", all("Rustup 工具链", "Rustup toolchain", "Rustup ツールチェーン", "Rustup-Toolchain", "Toolchain Rustup", "Rustup 툴체인", "Toolchain de Rustup"))
        add("item.editor_cache", all("%@ 缓存与日志", "%@ caches and logs", "%@ のキャッシュとログ", "%@-Caches und Protokolle", "Caches et journaux %@", "%@ 캐시 및 로그", "Cachés y registros de %@"))
        add("item.editor_db", all("%@ 状态数据库", "%@ state database", "%@ の状態データベース", "%@-Zustandsdatenbank", "Base d’état %@", "%@ 상태 데이터베이스", "Base de estado de %@"))
        add("item.editor_db_backup", all("%@ 数据库备份", "%@ database backup", "%@ のデータベースバックアップ", "%@-Datenbanksicherung", "Sauvegarde de base %@", "%@ 데이터베이스 백업", "Copia de base de %@"))
        add("item.leftover", all("%@ 残余", "%@ leftovers", "%@ の残骸", "%@-Reste", "Résidus %@", "%@ 잔여물", "Restos de %@"))
        add("item.snapshots", all("本地 Time Machine 快照", "Local Time Machine snapshots", "ローカル Time Machine スナップショット", "Lokale Time-Machine-Snapshots", "Instantanés Time Machine locaux", "로컬 Time Machine 스냅샷", "Instantáneas locales de Time Machine"))
        add("item.ios_backup", all("iOS 本地备份", "Local iOS backups", "iOS ローカルバックアップ", "Lokale iOS-Backups", "Sauvegardes iOS locales", "iOS 로컬 백업", "Copias locales de iOS"))
        add("item.trash", all("废纸篓", "Trash", "ゴミ箱", "Papierkorb", "Corbeille", "휴지통", "Papelera"))
        add("item.shared", all("Shared · %@", "Shared · %@", "Shared · %@", "Shared · %@", "Shared · %@", "Shared · %@", "Shared · %@"))
        add("item.vm", all("虚拟内存 / 休眠文件", "Virtual memory / sleep image", "仮想メモリ / スリープイメージ", "Virtueller Speicher / Ruhezustand", "Mémoire virtuelle / image de veille", "가상 메모리 / 잠자기 이미지", "Memoria virtual / imagen de reposo"))
        add("item.purgeable", all("系统可清除空间（估算）", "Purgeable space (estimate)", "消去可能領域（推定）", "Freigebbarer Speicher (Schätzung)", "Espace purgable (estimation)", "제거 가능 공간(추정)", "Espacio liberable (estimado)"))
        add("item.other_user", all("其他用户：%@", "Other user: %@", "他のユーザー：%@", "Anderer Benutzer: %@", "Autre utilisateur : %@", "다른 사용자: %@", "Otro usuario: %@"))
        add("detail.user_caches", all("位置：~/Library/Caches", "Location: ~/Library/Caches", "場所：~/Library/Caches", "Ort: ~/Library/Caches", "Emplacement : ~/Library/Caches", "위치: ~/Library/Caches", "Ubicación: ~/Library/Caches"))
        add("detail.user_logs", all("位置：~/Library/Logs", "Location: ~/Library/Logs", "場所：~/Library/Logs", "Ort: ~/Library/Logs", "Emplacement : ~/Library/Logs", "위치: ~/Library/Logs", "Ubicación: ~/Library/Logs"))
        add("detail.snapshots", all("使用 tmutil deletelocalsnapshots /", "Uses tmutil deletelocalsnapshots /", "tmutil deletelocalsnapshots / を使用", "Verwendet tmutil deletelocalsnapshots /", "Utilise tmutil deletelocalsnapshots /", "tmutil deletelocalsnapshots / 사용", "Usa tmutil deletelocalsnapshots /"))
        add("detail.purgeable", all("来自卷容量 API", "From volume capacity APIs", "ボリューム容量 API より", "Aus Volume-Kapazitäts-APIs", "Issu des API de capacité du volume", "볼륨 용량 API에서", "Desde las API de capacidad del volumen"))

        // overwrite small_merge with correct Chinese
        add("scan.small_merge", all(
            "小于 %@ 的项目合并",
            "Merged items smaller than %@",
            "%@ 未満の項目をまとめたもの",
            "Zusammengeführte Elemente kleiner als %@",
            "Éléments fusionnés de moins de %@",
            "%@ 미만 항목 합침",
            "Elementos fusionados menores que %@"
        ))

        return t
    }()
}
