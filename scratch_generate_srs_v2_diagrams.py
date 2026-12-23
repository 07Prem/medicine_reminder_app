import os
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, FancyArrowPatch

OUT_DIR = os.path.join(os.path.dirname(__file__), 'scratch_diagrams')
os.makedirs(OUT_DIR, exist_ok=True)

# Brand palette matching AppTheme
PRIMARY = '#B85C38'
SECONDARY = '#D98B68'
ACCENT = '#E7A83E'
DARK = '#292521'
MUTED = '#756E66'
SAND = '#F6F1E8'
CREAM = '#FFFDFC'
BORDER = '#E9DFD2'
BLUE = '#2E6F95'
BLUE_BG = '#EAF3F8'
GREEN = '#3C7A57'
GREEN_BG = '#EAF5EE'
PURPLE = '#6A4C93'
PURPLE_BG = '#F1ECF8'
RED = '#B94A48'
RED_BG = '#FBECEC'


def draw_box(ax, x, y, w, h, title, subtitle='', fc=CREAM, ec=PRIMARY, lw=1.6, title_color=DARK, sub_color=MUTED, fontsize=9.5, subsize=7.5):
    box = FancyBboxPatch(
        (x, y), w, h,
        boxstyle='round,pad=0.012,rounding_size=0.018',
        facecolor=fc, edgecolor=ec, linewidth=lw, zorder=3
    )
    ax.add_patch(box)
    if subtitle:
        ax.text(x + w / 2, y + h * 0.65, title, ha='center', va='center', fontsize=fontsize, fontweight='bold', color=title_color, zorder=4)
        ax.text(x + w / 2, y + h * 0.30, subtitle, ha='center', va='center', fontsize=subsize, color=sub_color, zorder=4)
    else:
        ax.text(x + w / 2, y + h / 2, title, ha='center', va='center', fontsize=fontsize, fontweight='bold', color=title_color, zorder=4)


def draw_arrow(ax, x1, y1, x2, y2, color=DARK, lw=1.3, label='', lx=None, ly=None, style='-|>', rad=0.0, ls='-'):
    arr = FancyArrowPatch(
        (x1, y1), (x2, y2),
        arrowstyle=style,
        mutation_scale=12,
        linewidth=lw,
        color=color,
        linestyle=ls,
        connectionstyle=f'arc3,rad={rad}',
        zorder=2
    )
    ax.add_patch(arr)
    if label:
        tx = (x1 + x2) / 2 if lx is None else lx
        ty = (y1 + y2) / 2 if ly is None else ly
        ax.text(tx, ty, label, ha='center', va='center', fontsize=7, color=DARK,
                bbox=dict(boxstyle='round,pad=0.18', fc='white', ec='none', alpha=0.92), zorder=5)


def new_fig(title, w=11, h=6.2):
    fig, ax = plt.subplots(figsize=(w, h), dpi=200)
    fig.patch.set_facecolor('white')
    ax.set_facecolor('white')
    ax.set_xlim(0, 1)
    ax.set_ylim(0, 1)
    ax.axis('off')
    ax.text(0.5, 0.96, title, ha='center', va='center', fontsize=13.5, fontweight='bold', color=DARK)
    ax.plot([0.08, 0.92], [0.925, 0.925], color=BORDER, lw=1.5)
    return fig, ax


def save(fig, name):
    path = os.path.join(OUT_DIR, name)
    fig.tight_layout(pad=0.3)
    fig.savefig(path, dpi=200, bbox_inches='tight', facecolor='white')
    plt.close(fig)
    print(f'Saved {path}')


def make_system_context():
    fig, ax = new_fig('Figure 1: System Context Diagram (Medicine Reminder App v2.0)', 11, 6.2)

    # Center system
    draw_box(ax, 0.34, 0.34, 0.32, 0.32,
             'Medicine Reminder App\n(Flutter Android / iOS / Web)',
             'Auth + OTP • Medicine CRUD\nLooping Alarms • ML Kit OCR\nPer-User SQLite v4 Isolation',
             fc=SAND, ec=PRIMARY, lw=2.4, title_color=PRIMARY, fontsize=10.5, subsize=8)

    # Surrounding actors / external systems
    draw_box(ax, 0.04, 0.68, 0.22, 0.16, 'End User / Patient',
             'Manages medicines,\nscans prescriptions,\nresponds to alarms', fc=BLUE_BG, ec=BLUE)
    draw_box(ax, 0.04, 0.16, 0.22, 0.16, 'Device Camera &\nGallery Storage',
             'Prescription & medicine\nstrip photos for OCR', fc=GREEN_BG, ec=GREEN)
    draw_box(ax, 0.74, 0.70, 0.22, 0.15, 'Firebase Auth\n(e-com-e41a4)',
             'Phone Auth SMS OTP\n& Play Integrity', fc=PURPLE_BG, ec=PURPLE)
    draw_box(ax, 0.74, 0.43, 0.22, 0.15, 'Gmail SMTP &\nSMS Gateways',
             'mailer SMTP • Fast2SMS\nMSG91 • Twilio REST', fc='#FFF7E6', ec=ACCENT)
    draw_box(ax, 0.74, 0.16, 0.22, 0.15, 'PHP 8 + MySQL 8\nREST Backend',
             '12 API Endpoints\nBearer Token Sessions', fc=RED_BG, ec=RED)
    draw_box(ax, 0.37, 0.73, 0.26, 0.14, 'Android OS Services',
             'AccountManager • AlarmManager\nMediaPlayer • Vibrator', fc='#F3F4F6', ec=MUTED)
    draw_box(ax, 0.37, 0.08, 0.26, 0.14, 'Google ML Kit\nOn-Device OCR',
             'Offline Latin Text Recognition\n(Zero cloud image upload)', fc=GREEN_BG, ec=GREEN)

    # Arrows
    draw_arrow(ax, 0.26, 0.72, 0.36, 0.62, color=BLUE, label='Input / Actions')
    draw_arrow(ax, 0.34, 0.56, 0.24, 0.68, color=BLUE, label='UI / Alarms')
    draw_arrow(ax, 0.26, 0.28, 0.35, 0.39, color=GREEN, label='Images')
    draw_arrow(ax, 0.50, 0.73, 0.50, 0.66, color=MUTED, style='<->', label='Native Channels')
    draw_arrow(ax, 0.50, 0.34, 0.50, 0.22, color=GREEN, style='<->', label='OCR Text')
    draw_arrow(ax, 0.66, 0.58, 0.74, 0.74, color=PURPLE, style='<->', label='Phone OTP')
    draw_arrow(ax, 0.66, 0.50, 0.74, 0.50, color=ACCENT, style='<->', label='SMTP / HTTPS')
    draw_arrow(ax, 0.66, 0.42, 0.74, 0.25, color=RED, style='<->', label='REST JSON')

    save(fig, 'srs_v2_context.png')


def make_architecture():
    fig, ax = new_fig('Figure 2: Layered System Architecture (Frontend, Native & Backend)', 11.4, 6.8)

    # Presentation layer
    draw_box(ax, 0.04, 0.70, 0.58, 0.18, 'Presentation Layer (Flutter Material 3 — 16 Screens & 6 Widgets)',
             'Auth: Splash, Login (Account Chooser), Register, OTP Verification, Mobile Login, Forgot Password\n'
             'Core: MainShell (IndexedStack), Home, Medicines, Add/Edit, Details, History, Settings\n'
             'Special: SmartScannerScreen, ScannerReviewScreen, Full-Screen AlarmRingingScreen',
             fc=SAND, ec=PRIMARY, lw=1.8, subsize=7.4)

    # State & Repository layer
    draw_box(ax, 0.04, 0.49, 0.58, 0.15, 'State Management & Repository Layer (Provider + Repository Pattern)',
             'MedicineProvider (Multi-User Session, Foreground Alarm Monitor, OTP State, Image Cache)\n'
             'MedicineRepository (User-Scoped CRUD, Reminder Sync, Skip-Today Scheduling)',
             fc=BLUE_BG, ec=BLUE, lw=1.6, subsize=7.4)

    # Services layer
    draw_box(ax, 0.04, 0.27, 0.58, 0.16, 'Domain Services Layer (7 Specialized Services)',
             'NotificationService • StorageService • ScannerService (ML Kit + Fuzzy Match)\n'
             'MedicineRecommendationService (700+ meds) • OtpEmailService (Gmail SMTP)\n'
             'SmsOtpService (Fast2SMS/MSG91/Twilio/PHP) • FirebasePhoneAuthService',
             fc=GREEN_BG, ec=GREEN, lw=1.6, subsize=7.4)

    # Platform / Local storage
    draw_box(ax, 0.04, 0.06, 0.28, 0.15, 'Local Persistence (On-Device)',
             'SQLite v4 (userId isolated)\nSharedPreferences (per-user prefs)\nApp Documents (medicine photos)',
             fc='#FFF7E6', ec=ACCENT, lw=1.6, subsize=7.2)
    draw_box(ax, 0.34, 0.06, 0.28, 0.15, 'Native Android (MainActivity.kt)',
             'MethodChannel: medicine_reminder/device\nAccountManager • Looping MediaPlayer\nVibrator • Exact Alarm Intents',
             fc='#F3F4F6', ec=DARK, lw=1.6, subsize=7.2)

    # Right column: Backend & Cloud
    draw_box(ax, 0.67, 0.65, 0.29, 0.23, 'Firebase Cloud\n(Project: e-com-e41a4)',
             'Firebase Core 5.3.0\nFirebase Auth 7.2.0\nSHA-1 & SHA-256 Verified\nPhone Auth SMS + Test Numbers',
             fc=PURPLE_BG, ec=PURPLE, lw=1.8, subsize=7.4)

    draw_box(ax, 0.67, 0.37, 0.29, 0.22, 'External OTP Gateways',
             'Gmail SMTP (mailer 7.3.1)\nFast2SMS Quick SMS (route: q)\nMSG91 OTP API v5\nTwilio Messages REST API',
             fc='#FFF7E6', ec=ACCENT, lw=1.8, subsize=7.4)

    draw_box(ax, 0.67, 0.06, 0.29, 0.25, 'PHP 8 + MySQL 8 Backend',
             'db.php (PDO + Bearer Sessions)\n9 Auth Endpoints (/api/auth/*)\n1 Bulk Meds (/api/medicines/*)\n2 OCR APIs (/api/scanner/*)\n8 Normalized InnoDB Tables',
             fc=RED_BG, ec=RED, lw=1.8, subsize=7.4)

    # Vertical connectors
    draw_arrow(ax, 0.33, 0.70, 0.33, 0.64, style='<->')
    draw_arrow(ax, 0.33, 0.49, 0.33, 0.43, style='<->')
    draw_arrow(ax, 0.18, 0.27, 0.18, 0.21, style='<->')
    draw_arrow(ax, 0.48, 0.27, 0.48, 0.21, style='<->')

    # Cross connectors
    draw_arrow(ax, 0.62, 0.37, 0.67, 0.75, color=PURPLE, ls='--', label='TLS')
    draw_arrow(ax, 0.62, 0.35, 0.67, 0.48, color=ACCENT, ls='--', label='SMTP/\nHTTPS')
    draw_arrow(ax, 0.62, 0.31, 0.67, 0.18, color=RED, ls='--', label='REST\nJSON')

    save(fig, 'srs_v2_architecture.png')


def make_er_diagram():
    fig, ax = new_fig('Figure 3: Entity-Relationship Diagram (MySQL Server + SQLite v4 Local)', 11.4, 6.8)

    # Left: MySQL Server section
    ax.add_patch(FancyBboxPatch((0.025, 0.05), 0.62, 0.84, boxstyle='round,pad=0.01,rounding_size=0.02',
                                fc='#FAFAFA', ec=BORDER, lw=1.3, ls='--', zorder=0))
    ax.text(0.335, 0.865, 'MySQL 8.0+ Backend Schema (medicine_reminder_db)', ha='center', fontsize=9.5, fontweight='bold', color=PRIMARY)

    draw_box(ax, 0.05, 0.60, 0.18, 0.21, 'users',
             'PK id (VARCHAR 36)\nname\nUQ email\npassword_hash\nphone, timestamps', fc=SAND, ec=PRIMARY, fontsize=9, subsize=6.8)
    draw_box(ax, 0.26, 0.64, 0.18, 0.17, 'user_auth_providers',
             'PK id\nFK user_id -> users\nprovider (ENUM)\nprovider_uid', fc=BLUE_BG, ec=BLUE, fontsize=8.3, subsize=6.7)
    draw_box(ax, 0.46, 0.64, 0.16, 0.17, 'user_sessions',
             'PK token_hash (64)\nFK user_id -> users\nexpires_at\ncreated_at', fc=BLUE_BG, ec=BLUE, fontsize=8.3, subsize=6.7)

    draw_box(ax, 0.05, 0.31, 0.19, 0.22, 'medicines',
             'PK id (VARCHAR 36)\nFK user_id -> users\nname, generic_name\ndosage, type, frequency\nreminder_times, dates\nis_active, image_path', fc=GREEN_BG, ec=GREEN, fontsize=9, subsize=6.5)
    draw_box(ax, 0.28, 0.33, 0.18, 0.18, 'medicine_intakes',
             'PK id (VARCHAR 64)\nFK medicine_id\nscheduled_time\nactual_time, status\ndate (DATE)', fc=GREEN_BG, ec=GREEN, fontsize=8.5, subsize=6.7)
    draw_box(ax, 0.48, 0.34, 0.145, 0.17, 'password_resets',
             'PK id\nFK user_id\ntoken_hash\nexpires_at, used', fc=PURPLE_BG, ec=PURPLE, fontsize=8, subsize=6.6)

    draw_box(ax, 0.05, 0.08, 0.26, 0.17, 'scanned_prescriptions',
             'PK id (VARCHAR 36)\nFK user_id -> users\nscan_type (ENUM)\nraw_ocr_text, detected_count', fc='#FFF7E6', ec=ACCENT, fontsize=8.3, subsize=6.7)
    draw_box(ax, 0.35, 0.08, 0.27, 0.17, 'mobile_otps',
             'PK id (VARCHAR 36)\nmobile_number (INDEX)\notp_hash (bcrypt)\nexpires_at, verified', fc='#FFF7E6', ec=ACCENT, fontsize=8.5, subsize=6.7)

    # Relationships in MySQL
    draw_arrow(ax, 0.23, 0.72, 0.26, 0.72, lw=1.2, label='1:N', ly=0.75)
    draw_arrow(ax, 0.23, 0.63, 0.46, 0.68, lw=1.0, ls=':')
    draw_arrow(ax, 0.14, 0.60, 0.14, 0.53, lw=1.3, label='1:N', lx=0.11)
    draw_arrow(ax, 0.24, 0.42, 0.28, 0.42, lw=1.3, label='1:N', ly=0.45)
    draw_arrow(ax, 0.14, 0.31, 0.14, 0.25, lw=1.2, label='1:N', lx=0.11)
    draw_arrow(ax, 0.23, 0.60, 0.48, 0.47, lw=1.0, ls=':')

    # Right: SQLite v4 Local section
    ax.add_patch(FancyBboxPatch((0.675, 0.05), 0.30, 0.84, boxstyle='round,pad=0.01,rounding_size=0.02',
                                fc='#FAFAFA', ec=BORDER, lw=1.3, ls='--', zorder=0))
    ax.text(0.825, 0.865, 'SQLite v4 Local Device DB\n(medicine_reminder.db)', ha='center', fontsize=9, fontweight='bold', color=BLUE)

    draw_box(ax, 0.70, 0.56, 0.25, 0.24, 'medicines (Indexed)',
             'PK id (TEXT)\nIDX userId (TEXT)\nname, dosage, type\nfrequency, reminderTimes\nstartDate, endDate\nnotes, instructions, qty\nisActive, imagePath', fc=SAND, ec=PRIMARY, fontsize=8.5, subsize=6.7)
    draw_box(ax, 0.70, 0.28, 0.25, 0.22, 'history (Indexed)',
             'PK id (TEXT)\nIDX userId (TEXT)\nFK medicineId (CASCADE)\nmedicineName, dosage\nscheduledTime, actualTime\nstatus, date', fc=BLUE_BG, ec=BLUE, fontsize=8.5, subsize=6.7)
    draw_box(ax, 0.70, 0.09, 0.25, 0.13, 'medicine_images (Web)',
             'PK id (TEXT)\nbytes (BLOB)', fc=GREEN_BG, ec=GREEN, fontsize=8.3, subsize=6.9)

    draw_arrow(ax, 0.825, 0.56, 0.825, 0.50, lw=1.3, label='1:N', lx=0.865)

    save(fig, 'srs_v2_erd.png')


def make_auth_flow():
    fig, ax = new_fig('Figure 4: Multi-Provider Authentication & Mandatory OTP Flow', 11.2, 5.8)

    draw_box(ax, 0.04, 0.64, 0.18, 0.18, 'Login Screen',
             'Email • Register\nGoogle • Facebook\nX • Mobile', fc=SAND, ec=PRIMARY)

    # Paths
    draw_box(ax, 0.28, 0.72, 0.21, 0.13, 'Google (Android)',
             'Native AccountManager\nChoose an account', fc=BLUE_BG, ec=BLUE, fontsize=8.8, subsize=7)
    draw_box(ax, 0.28, 0.52, 0.21, 0.13, 'Email / Register /\nFacebook / X',
             'SHA-256 Check or\nSaved Account Chooser', fc=GREEN_BG, ec=GREEN, fontsize=8.4, subsize=6.9)
    draw_box(ax, 0.28, 0.28, 0.21, 0.15, 'Mobile Phone\n(+91 10-digit)',
             'Firebase Phone Auth\n(or Fast2SMS/MSG91/\nTwilio / PHP API)', fc=PURPLE_BG, ec=PURPLE, fontsize=8.4, subsize=6.8)

    # OTP verification
    draw_box(ax, 0.55, 0.56, 0.20, 0.23, 'Gmail SMTP OTP\nVerification',
             '6-Digit Code Emailed\nNEVER shown on screen\n5-min expiry • 30s resend\nMax 5 wrong attempts',
             fc='#FFF7E6', ec=ACCENT, fontsize=8.8, subsize=6.9)
    draw_box(ax, 0.55, 0.26, 0.20, 0.19, 'SMS OTP\nVerification',
             'Auto-retrieval or\n6-digit manual entry\nFirebase / Gateway check',
             fc=PURPLE_BG, ec=PURPLE, fontsize=8.8, subsize=6.9)

    # Session Activation
    draw_box(ax, 0.80, 0.40, 0.17, 0.28, 'Isolated Session\nActivation',
             'Clear old state\nStop old alarms\nBind userId\nLoad ONLY user DB\nRestore user alarms\nOpen MainShell',
             fc=GREEN_BG, ec=GREEN, lw=2, fontsize=8.6, subsize=6.8)

    # Security error box
    draw_box(ax, 0.55, 0.06, 0.20, 0.12, 'Reject / Lockout',
             'Wrong OTP / Expired /\n5 failed attempts', fc=RED_BG, ec=RED, fontsize=8.5, subsize=6.9)

    draw_arrow(ax, 0.22, 0.76, 0.28, 0.78, color=BLUE)
    draw_arrow(ax, 0.22, 0.70, 0.28, 0.58, color=GREEN)
    draw_arrow(ax, 0.22, 0.66, 0.28, 0.36, color=PURPLE)
    draw_arrow(ax, 0.49, 0.78, 0.55, 0.71, color=BLUE)
    draw_arrow(ax, 0.49, 0.59, 0.55, 0.64, color=GREEN)
    draw_arrow(ax, 0.49, 0.36, 0.55, 0.36, color=PURPLE)
    draw_arrow(ax, 0.75, 0.67, 0.80, 0.58, color=GREEN, label='Valid')
    draw_arrow(ax, 0.75, 0.36, 0.80, 0.49, color=GREEN, label='Valid')
    draw_arrow(ax, 0.65, 0.26, 0.65, 0.18, color=RED, ls='--')
    draw_arrow(ax, 0.55, 0.12, 0.13, 0.64, color=RED, ls=':', rad=-0.22, label='Retry / Resend', lx=0.22, ly=0.14)

    save(fig, 'srs_v2_auth_flow.png')


def make_alarm_flow():
    fig, ax = new_fig('Figure 5: Real Phone Alarm Scheduling, Ringing & Stop-on-Taken Lifecycle', 11.2, 5.6)

    draw_box(ax, 0.03, 0.52, 0.17, 0.23, 'Schedule\nMedicine',
             'Start/End Dates\nReminder Times\nSound Channel\n(userId scoped)', fc=SAND, ec=PRIMARY, fontsize=8.8, subsize=7)
    draw_box(ax, 0.24, 0.52, 0.19, 0.23, 'NotificationService\n(v2 Channels)',
             'Legacy TZ Normalize\nExact / Inexact Fallback\nFLAG_INSISTENT [4]\nfullScreenIntent: true', fc=BLUE_BG, ec=BLUE, fontsize=8.5, subsize=6.8)
    draw_box(ax, 0.47, 0.52, 0.18, 0.23, 'Alarm Fires\n(Foreground/Bg)',
             'Wakes locked screen\nLooping TYPE_ALARM\nMediaPlayer + Vibrator\nAlarmRingingScreen', fc='#FFF7E6', ec=ACCENT, lw=2, fontsize=8.6, subsize=6.8)

    # Outcomes
    draw_box(ax, 0.72, 0.66, 0.24, 0.16, 'MARK TAKEN / SKIPPED',
             'Stop ringtone & vibrator\nCancel active + snooze alarm\nSkip today, repeat tomorrow',
             fc=GREEN_BG, ec=GREEN, fontsize=8.4, subsize=6.8)
    draw_box(ax, 0.72, 0.42, 0.24, 0.16, 'SNOOZE 10 MIN',
             'Stop current ringtone\nSchedule +10 min alarm\n(Works in bg isolate too!)',
             fc=PURPLE_BG, ec=PURPLE, fontsize=8.4, subsize=6.8)
    draw_box(ax, 0.72, 0.18, 0.24, 0.16, 'DISMISS',
             'Stop ringtone & vibrator\nDose remains Pending/Missed',
             fc=RED_BG, ec=RED, fontsize=8.4, subsize=6.8)

    # Bottom lifecycle sync
    draw_box(ax, 0.24, 0.14, 0.41, 0.16, 'Persistence & Lifecycle Hooks',
             'BootReceiver reschedules on device reboot • App resume re-syncs\nLogout cancels ALL user alarms • Expired endDates auto-skipped',
             fc='#F3F4F6', ec=MUTED, fontsize=8.5, subsize=6.9)

    draw_arrow(ax, 0.20, 0.64, 0.24, 0.64)
    draw_arrow(ax, 0.43, 0.64, 0.47, 0.64)
    draw_arrow(ax, 0.65, 0.68, 0.72, 0.74, color=GREEN)
    draw_arrow(ax, 0.65, 0.60, 0.72, 0.50, color=PURPLE)
    draw_arrow(ax, 0.65, 0.54, 0.72, 0.26, color=RED)
    draw_arrow(ax, 0.34, 0.30, 0.34, 0.52, color=MUTED, ls='--', label='Restore')
    draw_arrow(ax, 0.72, 0.74, 0.43, 0.75, color=GREEN, ls=':', rad=-0.20, label='Reschedule Tomorrow', lx=0.57, ly=0.86)

    save(fig, 'srs_v2_alarm_flow.png')


def make_scanner_flow():
    fig, ax = new_fig('Figure 6: Smart Medicine Scanner — On-Device ML Kit OCR & Validation', 11.2, 5.4)

    draw_box(ax, 0.03, 0.46, 0.17, 0.24, '1. Image Input',
             'Camera Photo or\nGallery Selection\n(Package or Rx Mode)', fc=SAND, ec=PRIMARY, fontsize=8.8, subsize=7)
    draw_box(ax, 0.24, 0.46, 0.18, 0.24, '2. ML Kit OCR',
             'On-Device Latin\nTextRecognizer\n(100% Offline, No\nCloud Image Upload)', fc=BLUE_BG, ec=BLUE, fontsize=8.8, subsize=6.8)
    draw_box(ax, 0.46, 0.46, 0.19, 0.24, '3. Strict Medical\nValidation Gate',
             'Checks Rx / Label signals\n+ catalogue matches\n+ strengths/forms', fc='#FFF7E6', ec=ACCENT, lw=2, fontsize=8.6, subsize=6.8)

    draw_box(ax, 0.70, 0.60, 0.26, 0.20, 'VALID: Parse & Fuzzy Match',
             'OCR typo recovery (Levenshtein)\nHomoglyph fix (0->o, 1->l, 5->s)\nPreserve OD/BD/TDS/HS/SOS\nOpen ScannerReviewScreen',
             fc=GREEN_BG, ec=GREEN, fontsize=8.4, subsize=6.8)
    draw_box(ax, 0.70, 0.18, 0.26, 0.20, 'REJECTED: Invalid Photo',
             'Random selfie, receipt, wall,\ncard, or blank image\nShow InvalidScanException\nOffer Retake / Choose Gallery',
             fc=RED_BG, ec=RED, fontsize=8.4, subsize=6.8)

    draw_box(ax, 0.24, 0.12, 0.36, 0.16, 'Clinical Safety Rule',
             'Never invents missing dosages or schedules.\nUnconfirmed fields flagged "Needs confirmation".',
             fc='#F3F4F6', ec=MUTED, fontsize=8.4, subsize=6.9)

    draw_arrow(ax, 0.20, 0.58, 0.24, 0.58)
    draw_arrow(ax, 0.42, 0.58, 0.46, 0.58)
    draw_arrow(ax, 0.65, 0.62, 0.70, 0.70, color=GREEN, label='Pass')
    draw_arrow(ax, 0.65, 0.52, 0.70, 0.28, color=RED, label='Fail')
    draw_arrow(ax, 0.83, 0.60, 0.52, 0.28, color=MUTED, ls=':')

    save(fig, 'srs_v2_scanner_flow.png')


if __name__ == '__main__':
    make_system_context()
    make_architecture()
    make_er_diagram()
    make_auth_flow()
    make_alarm_flow()
    make_scanner_flow()
    print('All 6 SRS v2 diagrams generated successfully.')
