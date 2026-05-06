# LifeTracker 📱

A personal iOS productivity app built with SwiftUI to help track daily habits, job applications, to-dos, and LeetCode progress — all in one place.

> Built for myself because I needed one tool that actually fits my life.

---

## 📸 Screenshots

<!-- Replace the placeholders below with your actual screenshots -->

| Tracker | Summary | Jobs |
|--------|---------|------|
| ![Tracker](screenshots/tracker.png) | ![Summary](screenshots/summary.png) | ![Jobs](screenshots/jobs.png) |

| To-Do | LeetCode | LeetCode Detail |
|-------|----------|----------------|
| ![Todo](screenshots/todo.png) | ![LeetCode](screenshots/leetcode.png) | ![Detail](screenshots/leetcode-detail.png) |

---

## 🎥 Demo

<!-- Drop your screen recording here after uploading to GitHub or YouTube -->
> Coming soon

---

## ✨ Features

### 📅 Activity Tracker
- Track any daily habit with a custom emoji and color
- Tap a date on the built-in calendar to log for any day
- Set daily goals with a progress bar and confetti 🎉 when you hit them
- Tracks streaks automatically

### 📊 Summary
- Weekly, monthly, and all-time counts per activity
- Streak counter per habit
- Quick stats for jobs tracked and todos completed

### 💼 Job Tracker
- Log job applications with company, role, status, applied date, job link, and full job description
- Filter by status: Applied, Phone Screen, Interview, Offer, Rejected, Ghosted
- Update application status with one tap

### ✅ To-Do List
- Add tasks with priority levels (Low / Medium / High) and optional due dates
- Auto-sorts by priority and due date
- Overdue tasks highlighted in red
- Completed tasks collapse into a togglable section

### 💻 LeetCode Journal
- Log solutions with question number, title, difficulty, language, and tags
- Paste and save your full solution code with monospaced syntax display
- Copy code to clipboard with one tap
- Filter by difficulty (Easy / Medium / Hard) and topic tags
- Search by number, title, or tag
- Link directly to the LeetCode problem

---

## 🛠 Tech Stack

- **Swift** & **SwiftUI** — built entirely with native iOS frameworks
- **UserDefaults + Codable** — lightweight local persistence
- **MVVM architecture** — single shared `AppViewModel` across all tabs
- **ConfettiSwiftUI** — goal celebration animation
- No backend, no accounts — fully offline and private

---

## 📁 Project Structure

```
LifeTracker/
├── ContentView.swift        # Models, AppViewModel, Activity Tracker, Tab setup
├── SummaryView.swift        # Stats and streaks per activity
├── JobTrackerView.swift     # Job application tracker
├── TodoView.swift           # To-do list
├── LeetCodeView.swift       # LeetCode solution journal
└── LifeTrackerApp.swift     # App entry point
```

---

## 🚀 Getting Started

1. Clone the repo
   ```bash
   git clone https://github.com/bruhitsyandrea/LifeTracker.git
   ```
2. Open `LifeTracker.xcodeproj` in Xcode
3. Install the [ConfettiSwiftUI](https://github.com/simibac/ConfettiSwiftUI) package via Swift Package Manager if not already resolved
4. Run on simulator or a physical device (iOS 16+)

---

## 👩‍💻 Author

**Yi-Wen (Andrea) Chen**  
[GitHub](https://github.com/bruhitsyandrea)
