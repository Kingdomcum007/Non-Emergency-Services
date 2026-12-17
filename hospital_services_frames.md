# Hospital Services App — Frame Layout Spec (for Flutter)

Design tokens (desaturated from originals):

- Primary cyan: `#5FBFC7` (was `#00E5FF`)
- Secondary blue (buttons/accents): `#4A78B5` (was `#0B7BF7`)
- Danger red: `#C1544D` (was `#FF3B30`)
- Warning/orange (delete dialog): `#C98A4B` (was `#FF8C00`)
- Font: bold sans-serif for headers, regular for body/placeholders
- Back button: circular light-cyan chip with `<` icon, top-left, most screens

---

## 1. Loading Screen (optional)

- Full-screen solid blue background (`#3E8EF7`-ish)
- Centered circular spinner (indeterminate progress indicator)
- No other elements

**Flutter**: `Scaffold(backgroundColor: blue, body: Center(child: CircularProgressIndicator()))`

---

## 2. Login (login.png)

- White background, content vertically centered-top
- Logo placeholder box (square, bordered, centered, label "logo or smt")
- Spacer
- TextField: "Enter your ID or Username" (bordered, rounded rect)
- TextField: "Password" (bordered, rounded rect, obscured)
- Primary button: "Login" (full-width, blue, rounded)
- Text row below button: "don't have an account" + tappable "sign in" link (blue)
- Bottom: Emergency call banner — full-width red rounded rect, phone icon in circle + two-line text "EMERGENCY / CALL 1669"

**Flutter widgets**: Column, Image/Container placeholder, 2x TextFormField, ElevatedButton, RichText/TextButton row, Container (emergency banner) with Row(Icon, Text).

---

## 3. Sign In — Choose Role (Doctor/Nurse/Patient variants)

Title: "Sign in for" (bold blue, centered) Three vertically-stacked selectable cards, each:

- Bordered square/rect image container (icon: patient/doctor/nurse)
- Label below, bold blue, centered: "Patient", "Doctor", "Nurse"

Two file variants exist: `Pantient_sign_in_op1` and `Doctor_Nurse_sign_in_op1` — same layout, likely each role tappable to navigate to the matching registration form.

**Flutter**: Column of 3 `GestureDetector`/`InkWell` cards → each with `Container` (icon) + `Text` label.

---

## 4. Sign In — Patient Registration Form (sign_in optional_1)

Scrollable form, top-aligned, labels above each field:

 1. **ID** — text field, placeholder "xxxxxxxxxxxxx"
 2. **Fullname** — text field, placeholder "Fullname"
 3. **Date of Birth** — text field w/ calendar icon suffix, placeholder "DD/MM/YYYY"
 4. **Phone No.** — text field, placeholder "+66 xxxxxxxxx"
 5. **User_Type** — dropdown field, placeholder "choose your type", chevron-down icon
 6. Checkbox: "confirm this information is yours"
 7. **Username** — text field
 8. **Password** — text field (obscured)
 9. Checkbox: "show password" (toggles obscureText)
10. Primary button: "Sign In" (full width, blue)

**Flutter**: `ListView`/`Column` in `SingleChildScrollView`; use `TextFormField` for each, `DropdownButtonFormField` for User_Type, `showDatePicker` for DOB field, `CheckboxListTile` x2, `ElevatedButton` at bottom.

---

## 5. Sign In — Doctor/Nurse Registration Form (Doctor_Nurse sign_in op1)

Same structure as Patient form but replaces User_Type dropdown + role-specific fields:

 1. **ID**
 2. **Fullname**
 3. **Date of Birth** (calendar icon)
 4. **Phone No.**
 5. **Start Date** (calendar icon) — *note: placeholder text incorrectly shows "Height", likely a copy-paste bug from another form*
 6. **Terminated Date** (calendar icon) — *placeholder incorrectly shows "Weight", same bug*
 7. Checkbox: "confirm this information is yours"
 8. **Username**
 9. **Password** (obscured) + "show password" checkbox
10. Button: "Sign In"

---

## 6. Sign In — Extended Form w/ Height & Weight (sign_in optional_2)

Same as Patient form (#4) but adds two extra fields after Phone No.:

1. ID, Fullname, Date of Birth, Phone No. (same as before)
2. **Height** — text field, placeholder "Height"
3. **Weight** — text field, placeholder "Weight"
4. Checkbox: "confirm this information is yours"
5. Username, Password, "show password" checkbox
6. Button: "Sign In"

---

## 7. Home

- **Header** (cyan rounded-bottom container): circular avatar icon (left), "Welcome, Username" (two-line text), settings gear icon (top-right, circular button)
- **Section: "Service"** (bold header, white bg)
  - Cyan rounded panel containing:
    - Row of 3 icon+label items: Appointment, Medical History, Message (each: white rounded-square icon tile + label below)
    - "More &gt;" pill button, bottom-right of panel
- **Section: "News/Event"** (bold header, white bg)
  - Cyan rounded panel containing:
    - Row of 2 cards (white rounded rects), each with "Image" placeholder box + "TEXT" placeholder
    - "More &gt;" pill button, bottom-right
- **Bottom navigation bar** (cyan bg, 4 items): Home (active/blue), Appointment, Medical History, Message — icon + label each

**Flutter**: `Scaffold` with `bottomNavigationBar: BottomNavigationBar` (4 items), body `ListView` of custom header widget + two "service panel" `Container`s with `GridView`/`Row` of icon tiles + "More" button, `Stack`/`Positioned` or `Align` for the pill buttons.

---

## 8. Appointment — Empty State / Tab: Hospital (make_appointment / Appointment.png)

- **Header**: cyan bar, back button (circle chip) + "Appointment" title
- **TabBar**: 2 tabs "Hospital" | "Status" (underline indicator, active tab has light-grey bg)
- **Hospital tab, empty state**: centered folder+question-mark icon illustration, "NO INFO" bold text below
- **Bottom**: full-width blue button "Make Appointment" (pinned to bottom)

**Flutter**: `DefaultTabController` + `TabBar`/`TabBarView`; empty state = `Column(mainAxisAlignment: center)` with icon + text; bottom button via `Scaffold.bottomNavigationBar` or `persistentFooterButtons`.

---

## 9. Appointment — Status Tab (Appointment_status_1)

- Same header + TabBar as above, "Status" tab active
- Below tabs: "Appointment Status" bold section title
- List item (single row shown, likely repeatable list):
  - Date bold: "4 September 2569"
  - "Time : ??:?? - ??:??"
  - "Hospital : ??? Hospital"
  - "Department : ???"
  - "Status : On Duty"
  - Chevron `>` icon on the right (tap to view detail → screen #10)
  - Divider line below

**Flutter**: `ListView.separated` of appointment summary cards; each row is `ListTile`-like custom widget with `trailing: Icon(chevron_right)`, `onTap` → navigate to detail.

---

## 10. Appointment — Detail / "Your Appointment" (Appointment_status_2)

- **Header**: cyan bar, back chip + "Appointment" title (outer)
- **Sub-header**: darker blue bar, white circular back chip + "Your Appointment" title
- Below: "Username" bold label, "ID. xxxxxxxxxxxxx" line
- **Info card** (light-grey rounded container) with icon+label+value rows:
  - 📍 Hospital: "??? Hospital" / Department: "???"
  - 🕐 Date&Time: "4 November 2569 | ??:??"
  - 📄 Reason: "???"
  - 📞 Phone No.: "xxxxxxxxxx"
  - 📄 Status: "On Duty"
- **Bottom**: two side-by-side buttons — "Postpone" (blue, left half) and "Cancel" (red, right half)

**Flutter**: `Column` with two header `Container`s stacked, then a grey `Card`/`Container` with `Column` of icon-label-value `Row`s, then bottom `Row(children:[Expanded(blue button), Expanded(red button)])`.

---

## 11. Make Appointment — Form (make_appointment.png)

- **Header**: cyan bar, back chip + "Appointment" title
- **Sub-header**: darker blue bar, white circular back chip + "Appointment" title
- Form fields (underline style, not boxed — differs from sign-in forms):
  1. **CITY**\* — dropdown (chevron)
  2. **Hospital**\* — dropdown (chevron)
  3. **Department**\* — dropdown (chevron)
  4. **Date**\* — text field w/ calendar icon
  5. **Time**\* — text field
  6. **Reason**\* — text field
- Bottom: full-width blue button "Make Appointment"

**Flutter**: Underline-style fields → `TextFormField` with `InputDecoration(border: UnderlineInputBorder())`; 3 dropdowns via `DropdownButtonFormField`; date field triggers `showDatePicker`.

---

## 12. Medical History (Medical_History.png)

- Header: cyan bar, back chip + "Medical History" title
- Content: chronological/timeline list grouped by year, then month:
  - Year label (bold blue, large): e.g. "2565"
  - Month label (bold black): e.g. "May"
  - Timeline entries: vertical line + dot marker, day number (bold large), then "??? Hospital" + "Department : ???", divider below
  - Repeats for each month/entry (e.g. "November"/17, "October"/27 under same year header)

**Flutter**: `ListView` grouped by year/month sections; each entry row = `Row(Timeline dot+line indicator, Column(day number, hospital, department))`. Consider `timeline_tile` package or custom `CustomPaint`/`Container` with a small vertical `Divider` for the connecting line.

---

## 13. Message — Chat Screen (Message.png)

- **Header**: cyan bar — back arrow, circular avatar, "Chat username" (bold) + "Active" status subtitle, call icon (right, circular)
- **Body**: chat bubble list
  - Date separator: centered grey text "Nov 4, 2569"
  - Incoming message: avatar (left) + username label above bubble + white outlined bubble, left-aligned
  - Outgoing message: mirrored — bubble left of avatar, right-aligned, avatar on right, label above
- **Bottom**: cyan bar with rounded white text input "Message" + emoji icon suffix

**Flutter**: `Scaffold` with `AppBar` custom (avatar+title+subtitle+call icon), body `ListView` of chat bubbles (`Align(alignment: left/right)` + `Container` bubble), bottom `Container` with `TextField` (rounded, suffixIcon emoji).

---

## 14. Personal Info (Personal_Info.png)

- Header: cyan bar, back chip + "Personal Info" title
- Body: light-grey background panel, underline-style read/editable fields:
  1. **ID** — value "xxxxxxxxxxxxxx"
  2. **Fullname** — value "Dania Dasvidaniya"
  3. **Phone No.** — value "xxxxxxxxxx"
  4. **Date of Birth** — "DD/MM/YYYY" + calendar icon
- Bottom: full-width blue button "Update Info"

**Flutter**: Grey `Container` wrapping `Column` of labeled `TextFormField`s (underline border), bottom pinned `ElevatedButton`.

---

## 15. Settings (Setting.png)

- Header: cyan bar, back chip + "Settings" title
- List (white bg), each row: leading icon, label, trailing chevron `>`, divider below row:
  1. Personal Info → navigates to #14
  2. "Delect Account" (typo for "Delete Account") → navigates to #16 confirmation dialog
- Below list (no divider/chevron): "Log out" row with leading logout icon (no trailing chevron)

**Flutter**: `ListView` of `ListTile(leading: Icon, title: Text, trailing: Icon(chevron_right), onTap:...)`; final "Log out" tile without trailing icon.

---

## 16. Delete Account — Confirmation Dialog (Delect_Account_pop_up)

- Full-bleed orange rounded modal/dialog
- Top-right: "X" close icon (white, bold)
- Bold white heading: "Are you sure to delect this account?" (typo: "delect" → "delete")
- White subtext: "After this account had delect, you can't Login or check the Info in this account anymore"
- Two stacked buttons:
  - "Delect this account" — solid red, full width, rounded
  - "Don't Delect this account" — outlined (cyan border), transparent bg, full width, rounded

**Flutter**: `showDialog` or `showModalBottomSheet` with orange `Container`, `Stack` for close icon, `Column(Text heading, Text subtext, ElevatedButton(red), OutlinedButton)`.

---

## Suggested Flutter Project Structure

```
lib/
  screens/
    loading_screen.dart
    login_screen.dart
    role_select_screen.dart
    signup_patient_screen.dart
    signup_staff_screen.dart
    home_screen.dart
    appointment_screen.dart        // TabBar: Hospital | Status
    appointment_detail_screen.dart
    make_appointment_screen.dart
    medical_history_screen.dart
    message_screen.dart
    settings_screen.dart
    personal_info_screen.dart
  widgets/
    app_header.dart                // reusable cyan header w/ back chip
    service_tile.dart
    news_card.dart
    chat_bubble.dart
    timeline_entry.dart
    delete_account_dialog.dart
```