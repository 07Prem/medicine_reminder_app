import requests
import base64
import os
import time
from PIL import Image

output_dir = 'scratch_diagrams'
os.makedirs(output_dir, exist_ok=True)

diagrams = {
    'fig01_context': '''graph TD
    User([Primary User / Patient]) <-->|Medicine Intake Logging & Schedule Management| App[Medicine Reminder Mobile App]
    Caregiver([Caregiver / Family Member<br/>Proposed]) <-.->|Monitoring Adherence & Missed Dose Alerts| App
    App -->|Schedules Exact Local Alarms| AlarmSys[OS Notification & Alarm Subsystem]
    App -->|Stores Records, Images & History| LocalDB[(Local SQLite & File Storage)]
    App -.->|Cloud Sync, Audit Logs & OCR Fallback| CloudAPI[PHP & MySQL Cloud Backend<br/>Proposed Architecture]
''',

    'fig02_architecture': '''graph TB
    subgraph Presentation_Layer [Presentation Layer - Flutter UI]
        Screens[Screens: Home, Medicines, Details, History, Settings, Scanner, Auth]
        Widgets[Widgets: CustomButton, CustomCard, AppImageWidget, ResponsiveContainer]
    end
    subgraph State_Layer [State Management Layer]
        Provider[MedicineProvider<br/>ChangeNotifier]
    end
    subgraph Repository_Layer [Repository Layer]
        Repo[MedicineRepository]
    end
    subgraph Service_Layer [Service & Core Layer]
        Storage[StorageService<br/>sqflite]
        Notif[NotificationService<br/>flutter_local_notifications]
        Scanner[ScannerService<br/>OCR Engine]
        Catalogue[MedicineRecommendationService<br/>Drug Database]
    end
    subgraph Storage_Layer [Local Storage Layer]
        SQLite[(SQLite DB<br/>medicine_reminder.db)]
        Prefs[(SharedPreferences<br/>Settings & Auth Keys)]
        DocsDir[(App Documents Directory<br/>Medicine Photo Files)]
    end
    subgraph Cloud_Layer [Planned Cloud Layer]
        PHPBackend[PHP 8.1 REST API]
        MySQL[(MySQL DB<br/>medicine_reminder_db)]
    end
    Presentation_Layer --> State_Layer
    State_Layer --> Repository_Layer
    Repository_Layer --> Service_Layer
    Storage --> SQLite
    Storage --> DocsDir
    State_Layer --> Prefs
    Repo --> Storage
    Repo --> Notif
    Scanner --> Catalogue
    Service_Layer -.-> Cloud_Layer
    PHPBackend --> MySQL
''',

    'fig03_use_case': '''graph LR
    User((Patient / User))
    Timer((System Clock))
    Caregiver((Caregiver<br/>Proposed))

    subgraph Medicine_Reminder_System [Medicine Reminder App]
        UC1[UC-01: Login & Session Mgmt]
        UC2[UC-02: Register User Account]
        UC3[UC-03: Add Medicine Record]
        UC4[UC-04: Edit Medicine Details]
        UC5[UC-05: Delete Medicine]
        UC6[UC-06: Schedule & Receive Reminders]
        UC7[UC-07: Log Dose Intake Status]
        UC8[UC-08: Filter & Review History]
        UC9[UC-09: Scan Medicine Packaging]
        UC10[UC-10: Scan Doctor Prescription]
        UC11[UC-11: Theme & Sound Settings]
        UC12[UC-12: Family Sharing & Alerts<br/>Proposed]
    end

    User --> UC1
    User --> UC2
    User --> UC3
    User --> UC4
    User --> UC5
    User --> UC7
    User --> UC8
    User --> UC9
    User --> UC10
    User --> UC11
    Timer --> UC6
    Caregiver -.-> UC12
''',

    'fig04_activity_login': '''flowchart TD
    Start([App Launch / Splash Screen]) --> CheckAuth{Is Logged In?<br/>SharedPreferences}
    CheckAuth -- Yes --> GoHome[Navigate to MainShell Dashboard]
    CheckAuth -- No --> ShowLogin[Display LoginScreen]
    ShowLogin --> InputCreds[Enter Email & Password]
    InputCreds --> ValidateForm{Form Valid?}
    ValidateForm -- No --> ShowFormErr[Display Validation Error Hints] --> ShowLogin
    ValidateForm -- Yes --> ReadUser[Lookup user_email in SharedPreferences]
    ReadUser --> UserExists{Account Exists &<br/>Password Matches?}
    UserExists -- No --> ShowAuthErr[Display Error: User not registered / Invalid password] --> ShowLogin
    UserExists -- Yes --> SetSession[Set is_logged_in=true & Current User Details]
    SetSession --> LoadData[Load User Medicines & History]
    LoadData --> GoHome
    GoHome --> End([User Ready on Dashboard])
''',

    'fig05_activity_add_medicine': '''flowchart TD
    Start([Tap Add Medicine]) --> OpenForm[Open AddEditMedicineScreen]
    OpenForm --> InputName[Type Medicine Name]
    InputName --> Autocomplete[Autocomplete Query to Drug Catalogue]
    Autocomplete --> SelectDrug[Select Catalogue Suggestion or Custom]
    SelectDrug --> SetDetails[Enter Dosage, Type, Frequency & Quantities]
    SetDetails --> SetSchedule[Configure Reminder Times & Dates]
    SetSchedule --> AttachPhoto{Attach Photo?}
    AttachPhoto -- Camera --> SnapPhoto[Capture from Device Camera]
    AttachPhoto -- Gallery --> PickPhoto[Choose from Image Gallery]
    AttachPhoto -- Skip --> ValidCheck[Form Validation Check]
    SnapPhoto --> ValidCheck
    PickPhoto --> ValidCheck
    ValidCheck --> IsFormValid{Required Fields Complete?}
    IsFormValid -- No --> ShowErr[Highlight Missing Required Fields] --> SetDetails
    IsFormValid -- Yes --> SavePhoto[Save Photo to Local Storage Directory]
    SavePhoto --> InsertDB[Insert Record into SQLite medicines Table]
    InsertDB --> CheckActive{Is Medicine Active?}
    CheckActive -- Yes --> ScheduleAlarm[Schedule Exact Alarms via NotificationService]
    CheckActive -- No --> RefreshProvider[Notify MedicineProvider & Update UI]
    ScheduleAlarm --> RefreshProvider
    RefreshProvider --> CloseScreen[Pop Screen back to Home Dashboard]
    CloseScreen --> End([Medicine Active & Scheduled])
''',

    'fig06_activity_reminder': '''flowchart TD
    Start([Schedule Saved]) --> CalcTime[Calculate Daily Trigger Datetime]
    CalcTime --> RegisterAlarm[Register exactAllowWhileIdle with NotificationService]
    RegisterAlarm --> WaitTime[System Clock Advances to Scheduled Time]
    WaitTime --> TriggerAlarm[OS AlarmManager Triggers BroadcastReceiver]
    TriggerAlarm --> ShowNotification[Display Notification Banner with Sound & Vibration]
    ShowNotification --> UserAction{User Action}
    UserAction -- Tap 'TAKE' on Banner/App --> RecordTaken[Set status='taken' & Log actualTime]
    UserAction -- Tap 'SKIP' --> RecordSkipped[Set status='skipped' & Log actualTime]
    UserAction -- No Action / Time Passes --> AutoMissed[App Detects Elapsed Time & Sets status='missed']
    RecordTaken --> UpdateProgress[Increment Today's Taken Progress Count]
    RecordSkipped --> UpdateProgress
    AutoMissed --> UpdateProgress
    UpdateProgress --> SaveHistory[Persist to SQLite history Table]
    SaveHistory --> End([Dashboard Refreshed])
''',

    'fig07_activity_scanner': '''flowchart TD
    Start([Open Smart Scanner]) --> SelectMode{Select Mode}
    SelectMode -- Package Mode --> PickPkgImg[Capture or Select Package Photo]
    SelectMode -- Prescription Mode --> PickRxImg[Capture or Select Prescription Photo]
    PickPkgImg --> ProcessPkg[Run OCR & Extract Strength, Form, Manufacturer]
    PickRxImg --> ProcessRx[Run OCR & Extract Clinical Codes OD/BD/TDS, Timing, Duration]
    ProcessPkg --> MatchPkgCatalogue[Fuzzy Match with Drug Database & Assign Confidence]
    ProcessRx --> MatchRxCatalogue[Extract Line-by-Line Drugs & Flag Needs Confirmation]
    MatchPkgCatalogue --> ReviewScreen[Open ScannerReviewScreen]
    MatchRxCatalogue --> ReviewScreen
    ReviewScreen --> UserReview[User Confirms / Edits Recognized Fields]
    UserReview --> ConfirmImport{User Confirms?}
    ConfirmImport -- Yes --> PopulateForm[Populate AddEditMedicineScreen Cards]
    ConfirmImport -- No / Cancel --> Retake[Adjust Image or Retake Photo] --> SelectMode
    PopulateForm --> End([Form Ready for User Save])
''',

    'fig08_activity_family': '''flowchart TD
    Start([Access Family Sharing - Proposed]) --> UserChoice{Action}
    UserChoice -- Create Family --> GenCode[Generate Unique Family Invite Code]
    UserChoice -- Join Family --> InputCode[Enter Family Invite Code]
    GenCode --> ShareCode[Share Code with Caregiver / Family Member]
    InputCode --> VerifyBackend[Send Code to Cloud Backend]
    VerifyBackend --> ValidCheck{Code Valid?}
    ValidCheck -- No --> ShowErr[Display Invalid Code Error] --> InputCode
    ValidCheck -- Yes --> LinkAccount[Associate Caregiver with Patient Profile]
    ShareCode --> LinkAccount
    LinkAccount --> SetPerms[Configure Permissions & Alerts]
    SetPerms --> SyncLoop[Patient Logs Medicine Intake on Device]
    SyncLoop --> CloudPush[Sync Log to Cloud MySQL Database]
    CloudPush --> CheckDose{Missed Dose Threshold Exceeded?}
    CheckDose -- Yes --> AlertCaregiver[Dispatch Push Notification to Caregiver Device]
    CheckDose -- No --> Dashboard[Update Shared Adherence History]
    AlertCaregiver --> Dashboard
    Dashboard --> End([Family Monitoring Active])
''',

    'fig09_dfd_lvl0': '''graph TD
    User([Primary User / Patient]) -->|User Credentials & Profile| App(0.0 Medicine Reminder System)
    User -->|Medicine Information & Photos| App
    User -->|Intake Logging: Taken / Skipped| App
    App -->|Reminders & Scheduled Alarm Notifications| User
    App -->|Daily Progress & Intake History Summaries| User
    Camera([Device Camera & Photo Gallery]) -->|Image Bitmaps & Files| App
    Clock([Device Clock & Alarm Subsystem]) -->|Time Trigger Events| App
    App -->|Exact Alarm Timestamps| Clock
    App -.->|Sync Payloads & OCR Requests| CloudAPI([PHP & MySQL Cloud Backend<br/>Proposed Architecture])
    CloudAPI -.->|Normalized OCR & Shared Logs| App
''',

    'fig10_dfd_lvl1': '''graph TD
    User([User / Patient]) -->|Credentials| P1(1.0 Authentication & Session Management)
    P1 -->|Session Token| D1[(D1: SharedPreferences)]
    User -->|Medicine Form Data| P2(2.0 Manage Medicines & Prescriptions)
    P2 -->|Medicine Records| D2[(D2: SQLite medicines Table)]
    P2 -->|Save Photo Files| D4[(D4: App Documents / Image BLOB)]
    P2 -->|Schedule Parameters| P3(3.0 Schedule & Deliver Reminders)
    P3 -->|Registered Alarm IDs| OSAlarm([OS Alarm Manager])
    OSAlarm -->|Alarm Event| P3
    P3 -->|Push Notification| User
    User -->|Dose Action| P4(4.0 Track & Log Intake History)
    P4 -->|Intake Status & Actual Times| D3[(D3: SQLite history Table)]
    D3 -->|Historical Records| User
    Camera([Device Camera]) -->|Image Stream| P5(5.0 OCR Scanning & Drug Matching)
    P5 -->|Query Drug Names| D5[(D5: In-Memory Drug Catalogue)]
    P5 -->|Populated Medicine Data| P2
    User -->|Theme & Sound Preferences| P6(6.0 App Configuration & Appearance)
    P6 -->|Save Preferences| D1
''',

    'fig11_erd': '''erDiagram
    USERS ||--o{ MEDICINES : owns
    USERS ||--o{ SCANNED_PRESCRIPTIONS : uploads
    MEDICINES ||--o{ MEDICINE_INTAKES : generates
    MEDICINES ||--o| MEDICINE_IMAGES : references

    USERS {
        string id PK
        string name
        string email UK
        string password_hash
        string phone
        datetime created_at
        datetime updated_at
    }

    MEDICINES {
        string id PK
        string user_id FK
        string name
        string generic_name
        string dosage
        string type
        string frequency
        string reminder_times
        date start_date
        date end_date
        string notes
        string instructions
        int quantity
        boolean is_active
        string image_path
        datetime created_at
    }

    MEDICINE_INTAKES {
        string id PK
        string medicine_id FK
        string medicine_name
        string dosage
        string scheduled_time
        datetime actual_time
        string status
        date date
    }

    MEDICINE_IMAGES {
        string id PK
        blob bytes
    }

    SCANNED_PRESCRIPTIONS {
        string id PK
        string user_id FK
        string scan_type
        text raw_ocr_text
        int detected_medicines_count
        datetime created_at
    }
''',

    'fig12_class': '''classDiagram
    class Medicine {
        +String id
        +String name
        +String dosage
        +String type
        +String frequency
        +List~String~ reminderTimes
        +DateTime startDate
        +DateTime endDate
        +String? notes
        +String? instructions
        +int? quantity
        +bool isActive
        +String? imagePath
        +DateTime createdAt
        +toMap() Map
        +fromMap(Map) Medicine
        +copyWith() Medicine
    }

    class MedicineIntake {
        +String id
        +String medicineId
        +String medicineName
        +String dosage
        +String scheduledTime
        +DateTime? actualTime
        +String status
        +String date
        +toMap() Map
        +fromMap(Map) MedicineIntake
        +copyWith() MedicineIntake
    }

    class MedicineRepository {
        -StorageService storage
        -NotificationService notifications
        +getMedicines() Future
        +addMedicine(Medicine) Future
        +updateMedicine(Medicine) Future
        +deleteMedicine(String) Future
        +getIntakesForDate(DateTime) Future
        +recordIntakeStatus(MedicineIntake, String) Future
    }

    class StorageService {
        -Database database
        +insertMedicine(Medicine) Future
        +updateMedicine(Medicine) Future
        +deleteMedicine(String) Future
        +getMedicines() Future
        +insertIntake(MedicineIntake) Future
        +getIntakes(String) Future
        +loadImage(String) Future
        +saveImage(String, XFile) Future
    }

    class NotificationService {
        -FlutterLocalNotificationsPlugin plugin
        +init() Future
        +scheduleNotification(...) Future
        +cancelNotification(int) Future
        +cancelAllNotifications() Future
    }

    class ScannerService {
        +scanMedicinePackage(bytes) Future
        +scanDoctorPrescription(bytes) Future
        +parsePackageText(String) ScannedPackageResult
        +parsePrescriptionText(String) ScannedPrescriptionResult
    }

    class MedicineProvider {
        -MedicineRepository repository
        -List~Medicine~ medicines
        -List~MedicineIntake~ todayIntakes
        -ThemeMode themeMode
        +loadData() Future
        +login(email, password) Future
        +register(name, email, password) Future
        +addMedicine(Medicine) Future
        +recordIntakeStatus(MedicineIntake, String) Future
        +setThemeMode(ThemeMode) Future
    }

    MedicineRepository --> StorageService : uses
    MedicineRepository --> NotificationService : uses
    MedicineProvider --> MedicineRepository : invokes
    MedicineRepository ..> Medicine : manages
    MedicineRepository ..> MedicineIntake : manages
''',

    'fig13_seq_add_medicine': '''sequenceDiagram
    autonumber
    actor User as Patient / User
    participant UI as AddEditMedicineScreen
    participant Prov as MedicineProvider
    participant Repo as MedicineRepository
    participant Storage as StorageService (SQLite)
    participant Notif as NotificationService (OS)

    User->>UI: Enter medicine details, times & photo
    User->>UI: Tap 'Save Medicine'
    UI->>UI: Validate required form inputs
    UI->>Prov: addMedicine(Medicine)
    Prov->>Repo: addMedicine(Medicine)
    Repo->>Storage: insertMedicine(Medicine)
    Storage->>Storage: Execute SQL INSERT into 'medicines'
    Storage-->>Repo: Insertion Confirmed
    alt Medicine is Active
        loop For each scheduled reminderTime
            Repo->>Notif: scheduleNotification(medId, timeStr)
            Notif->>Notif: Register exactAllowWhileIdle alarm
        end
    end
    Repo-->>Prov: Operation Completed
    Prov->>Prov: loadData() & notifyListeners()
    Prov-->>UI: State Updated
    UI-->>User: Pop Screen & Display Updated Schedule
''',

    'fig14_seq_reminder': '''sequenceDiagram
    autonumber
    actor OS as OS AlarmManager
    participant Recv as Boot/Alarm Receiver
    participant Notif as NotificationService
    actor User as Patient / User
    participant Home as HomeScreen
    participant Prov as MedicineProvider
    participant Repo as MedicineRepository
    participant Storage as StorageService (SQLite)

    OS->>Recv: Trigger Exact Alarm Timestamp
    Recv->>Notif: onReceive(scheduledNotification)
    Notif->>User: Display Notification Banner with Sound/Vibration
    User->>Home: Open App / View Next Reminder Card
    User->>Home: Tap 'TAKE' Button
    Home->>Prov: recordIntakeStatus(intake, 'taken')
    Prov->>Repo: updateIntake(updatedIntake)
    Repo->>Storage: updateIntake(updatedIntake)
    Storage->>Storage: UPDATE 'history' SET status='taken', actualTime=now()
    Storage-->>Repo: Record Updated
    Prov->>Prov: Recalculate todayProgress & notifyListeners()
    Prov-->>Home: Animated Progress Ring & Strikethrough Medicine
    Home-->>User: Visual Confirmation (100% Complete)
''',

    'fig15_seq_auth': '''sequenceDiagram
    autonumber
    actor User as Patient / User
    participant Login as LoginScreen
    participant Prov as MedicineProvider
    participant Prefs as SharedPreferences
    participant Shell as MainShell Dashboard

    User->>Login: Enter Email & Password
    User->>Login: Tap 'Login' Button
    Login->>Login: Validate Email Format & Password Field
    Login->>Prov: login(email, password)
    Prov->>Prefs: getString('user_' + normalizedEmail)
    Prefs-->>Prov: Return stored string ('Name:StoredPassword')
    alt Password Matches
        Prov->>Prefs: setBool('is_logged_in', true)
        Prov->>Prefs: setString('current_user_email', email)
        Prov->>Prefs: setString('current_user_name', name)
        Prov->>Prov: Update _isLoggedIn=true & notifyListeners()
        Prov-->>Login: Return true
        Login->>Shell: pushReplacement(MainShell)
        Shell-->>User: Display Home Dashboard
    else Password Mismatch or User Missing
        Prov-->>Login: Throw Exception('Incorrect password' / 'User not registered')
        Login-->>User: Display Red Error Alert Banner
    end
''',

    'fig16_state_lifecycle': '''stateDiagram-v2
    [*] --> Draft : User Opens Add Medicine
    Draft --> Active : Save Active Medicine
    Draft --> Paused : Save Inactive Medicine
    
    state Active {
        [*] --> Pending : Daily Schedule Initialized
        Pending --> Taken : User Taps TAKE (Logged actualTime)
        Pending --> Skipped : User Taps SKIP (Logged actualTime)
        Pending --> Missed : Scheduled Time Elapsed without Action
        Taken --> Pending : User Undoes / Resets Log
        Skipped --> Pending : User Undoes / Resets Log
    }

    Active --> Paused : User Toggles Switch (Reminders Cancelled)
    Paused --> Active : User Resumes Switch (Reminders Rescheduled)
    Active --> Deleted : User Deletes Medicine
    Paused --> Deleted : User Deletes Medicine
    
    Deleted --> [*] : Cascade Purge (History, Alarms & Photos Erased)
''',

    'fig17_component': '''graph TB
    subgraph Client_App [Cross-Platform Flutter Application]
        subgraph UI_Module [UI & Presentation Components]
            AuthUI[Auth Components: Login, Register, Mobile, Reset]
            HomeUI[Home & Medication Tracker Components]
            ScannerUI[Smart Scanner & Review Components]
            SettingsUI[Appearance & Settings Components]
        end
        subgraph Logic_Module [Business Logic Components]
            ProvComp[MedicineProvider State Engine]
            RepoComp[MedicineRepository Mediator]
        end
        subgraph Core_Services [Device Integration Services]
            StorageComp[StorageService - SQLite Manager]
            NotifComp[NotificationService - Alarm Scheduler]
            ScannerComp[ScannerService - Pattern Parser]
            RecComp[MedicineRecommendationService - Catalogue]
        end
        subgraph Local_Data [Local Persistent Repositories]
            SQLiteDB[(SQLite Database)]
            PrefsStore[(SharedPreferences)]
            FileStore[(App Sandboxed Filesystem)]
        end
    end

    subgraph Backend_Server [Planned Cloud Infrastructure]
        RESTGateway[PHP 8.1 REST API Gateway]
        MySQLDB[(MySQL 8.0 Cloud Database)]
        CloudOCR[Cloud OCR Vision Microservice]
    end

    UI_Module --> Logic_Module
    Logic_Module --> Core_Services
    StorageComp --> SQLiteDB
    StorageComp --> FileStore
    Logic_Module --> PrefsStore
    ScannerComp --> RecComp
    Core_Services -.-> RESTGateway
    RESTGateway --> MySQLDB
    RESTGateway --> CloudOCR
''',

    'fig18_deployment': '''graph TB
    subgraph Client_Device [Target Client Device: Android / iOS / Web]
        subgraph Device_Hardware [Hardware Layer]
            CameraHW[Camera Sensor & Gallery]
            ClockHW[Real-Time Clock & Alarm Timer]
            StorageHW[Non-Volatile Internal Flash Storage]
        end
        subgraph OS_Runtime [Operating System Runtime Layer]
            OSNotification[Notification & Exact Alarm Manager]
            OSFileSystem[Application Private Sandboxed Directory]
        end
        subgraph App_Sandbox [Flutter Application Container]
            FlutterRuntime[Flutter Engine & Dart Virtual Machine]
            SQLiteEngine[SQLite 3 Engine / sqflite plugin]
            SharedPrefsEngine[Platform Preferences Key-Value Store]
        end
    end

    subgraph Server_Environment [Planned Production Server Environment]
        subgraph Web_Server_Host [Linux / Windows Web Host]
            WebServer[Apache 2.4 / Nginx HTTP Server]
            PHPRuntime[PHP 8.1+ Execution Engine with PDO]
            MySQLServer[MySQL 8.0+ / MariaDB 10.4+ RDBMS]
        end
    end

    CameraHW --> FlutterRuntime
    ClockHW --> OSNotification
    FlutterRuntime --> OSNotification
    FlutterRuntime --> SQLiteEngine
    FlutterRuntime --> SharedPrefsEngine
    SQLiteEngine --> OSFileSystem
    OSFileSystem --> StorageHW
    FlutterRuntime -.->|HTTPS / TLS 1.3 REST| WebServer
    WebServer --> PHPRuntime
    PHPRuntime --> MySQLServer
''',

    'fig19_navigation': '''flowchart TD
    Splash[SplashScreen] -->|Authenticated| Shell[MainShell Bottom Nav]
    Splash -->|Not Authenticated| Login[LoginScreen]
    Login -->|Register Link| Register[RegisterScreen]
    Login -->|Forgot Password| Forgot[ForgotPasswordScreen]
    Login -->|Mobile Login| Mobile[MobileLoginScreen]
    Register -->|Success / Back| Login
    Forgot -->|Back| Login
    Mobile -->|Back| Login
    Login -->|Successful Auth| Shell

    subgraph Bottom_Navigation_Tabs [MainShell Tabs]
        Tab1[Tab 1: HomeScreen]
        Tab2[Tab 2: MedicinesScreen]
        Tab3[Tab 3: HistoryScreen]
        Tab4[Tab 4: SettingsScreen]
    end
    Shell --> Bottom_Navigation_Tabs

    Tab1 -->|Floating Action '+'| AddMed[AddEditMedicineScreen]
    Tab1 -->|Tap Medicine Card| MedDetails[MedicineDetailsScreen]
    Tab1 -->|Calendar Icon| DatePick[Date Picker Dialog]

    Tab2 -->|Floating Action '+'| AddMed
    Tab2 -->|Tap Medicine Card| MedDetails
    Tab2 -->|Filter Chips| Tab2

    Tab3 -->|Date Range Icon| RangePick[Date Range Picker]
    Tab3 -->|Medicine Filter| Tab3
    Tab3 -->|Status Filter| Tab3

    Tab4 -->|Sound Option| SoundDialog[Sound Selector Dialog]
    Tab4 -->|Privacy Option| PrivacyDialog[Privacy Policy Dialog]
    Tab4 -->|Logout Button| Login

    MedDetails -->|Edit Icon| AddMed
    MedDetails -->|Delete Icon| Tab2

    AddMed -->|Camera / Scan Icon| SmartScanner[SmartScannerScreen]
    SmartScanner -->|Process Scan| ReviewScanner[ScannerReviewScreen]
    ReviewScanner -->|Confirm Items| AddMed
''',

    'fig20_traceability': '''graph LR
    subgraph Business_Goals [Business Goals]
        BG1[BG-01: Medication Adherence]
        BG2[BG-02: Safety & Exact Timing]
        BG3[BG-03: Effortless Data Entry]
        BG4[BG-04: Offline Autonomy]
    end

    subgraph Functional_Requirements [Functional Requirements]
        FR_Auth[FR-01 to 05: Authentication]
        FR_Med[FR-06 to 12: Medicine Mgmt]
        FR_Notif[FR-13 to 14: Reminders & Intake]
        FR_Hist[FR-15: History Tracking]
        FR_OCR[FR-16 to 18: Photos & OCR]
        FR_Cfg[FR-19 to 20: Theme & Family]
    end

    subgraph System_Modules [System Modules & Screens]
        Mod_Auth[Auth Module / screens/auth]
        Mod_Med[Medication Module / screens/medicines]
        Mod_Home[Dashboard Module / screens/home]
        Mod_Hist[History Module / screens/history]
        Mod_Scan[Smart Scanner / screens/scanner]
        Mod_Set[Settings Module / screens/settings]
    end

    subgraph Test_Cases [Test Verification Cases]
        TC_A[TC-01 to 03: Auth Verification]
        TC_M[TC-04 to 07: Medicine CRUD Tests]
        TC_N[TC-08 to 10: Reminder & Intake Tests]
        TC_H[TC-11: History Filter Tests]
        TC_S[TC-12 to 14: Scanner & Autocomplete Tests]
        TC_C[TC-15: Theme & Preference Tests]
    end

    BG1 --> FR_Notif
    BG1 --> FR_Hist
    BG2 --> FR_Notif
    BG2 --> FR_Med
    BG3 --> FR_OCR
    BG3 --> FR_Med
    BG4 --> FR_Auth
    BG4 --> FR_Med

    FR_Auth --> Mod_Auth --> TC_A
    FR_Med --> Mod_Med --> TC_M
    FR_Notif --> Mod_Home --> TC_N
    FR_Hist --> Mod_Hist --> TC_H
    FR_OCR --> Mod_Scan --> TC_S
    FR_Cfg --> Mod_Set --> TC_C
'''
}

print(f"Total diagrams to process: {len(diagrams)}")

success_count = 0
for name, mcode in diagrams.items():
    file_path = os.path.join(output_dir, f"{name}.png")
    # Check if already exists and valid
    if os.path.exists(file_path):
        try:
            img = Image.open(file_path)
            if img.size[0] > 50 and img.size[1] > 50:
                print(f"[CACHE] {name}: OK {img.size}")
                success_count += 1
                continue
        except Exception:
            pass

    b64 = base64.b64encode(mcode.encode('utf-8')).decode('utf-8')
    url = f"https://mermaid.ink/img/{b64}?bgColor=white"
    
    for attempt in range(3):
        try:
            r = requests.get(url, timeout=20)
            if r.status_code == 200:
                with open(file_path, 'wb') as f:
                    f.write(r.content)
                img = Image.open(file_path)
                print(f"[DOWNLOADED] {name}: OK {img.size}")
                success_count += 1
                break
            else:
                print(f"[RETRY] {name} attempt {attempt+1} got HTTP {r.status_code}")
                time.sleep(1)
        except Exception as e:
            print(f"[RETRY] {name} attempt {attempt+1} error: {e}")
            time.sleep(1)
    else:
        print(f"[FAILED] {name} could not be downloaded!")

print(f"\nCompleted: {success_count}/{len(diagrams)} diagrams successfully processed.")
