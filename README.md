

# 🚀 AI Productivity App

An intelligent productivity application built with Flutter that combines task management, note-taking, AI assistance, and smart task planning in one modern mobile experience.
Demo



https://github.com/user-attachments/assets/de8d5289-5c28-49f2-ac77-1d428d5d11a9



## ✨ Features

### 📋 Task Management
- Create, edit, and delete tasks
- Set priorities (Low, Medium, High)
- Organize tasks by categories
- Due date scheduling
- Task completion tracking

### 🤖 AI Assistant
- Chat with AI directly inside the app
- Powered by Google Gemini
- Productivity recommendations
- Task planning assistance

### 🧠 AI Task Splitter
- Break large tasks into smaller actionable subtasks
- Automatic estimation of work steps
- One-click subtask creation

### 📝 Notes System
- Create notes
- Edit notes
- View note details
- Local storage support

### 🔐 Authentication
- User registration
- Login & Logout
- Supabase Authentication
- Secure session management

### ☁️ Cloud Integration
- Supabase backend
- User data synchronization
- Secure authentication

### 🎨 Modern UI
- Premium design
- Dark/Light theme support
- Smooth animations
- Responsive layout

---

## 🏗️ Architecture

This project follows **Clean Architecture** principles.

```text
lib/
├── core/
├── features/
│   ├── auth/
│   ├── tasks/
│   ├── notes/
│   ├── ai/
│   └── settings/
├── app.dart
└── main.dart
```

### Layers

- Presentation Layer
- Domain Layer
- Data Layer

### State Management

- Riverpod

---

## 🛠️ Technologies Used

### Frontend

- Flutter
- Dart
- Riverpod
- Flutter Animate

### Backend

- Supabase

### AI

- Google Gemini API

### Local Storage

- Hive CE

### Utilities

- UUID
- Intl


---

## 📱 Screens

### Authentication
- Login Screen
- Sign Up Screen
- Profile Screen

### Tasks
- Task Dashboard
- Add Task
- Edit Task

### Notes
- Notes List
- Add Note
- Note Details

### AI
- AI Chat Assistant
- AI Task Splitter



---

## ⚙️ Setup

### 1. Clone Repository



### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Configure Environment

Create your configuration file and add:

```dart
SUPABASE_URL=YOUR_URL
SUPABASE_ANON_KEY=YOUR_KEY
GEMINI_API_KEY=YOUR_KEY
```

### 4. Run Project

```bash
flutter run
```

---

## 🔑 API Configuration

### Supabase

Create a project at:

https://supabase.com

### Gemini API

Get your API key from:

https://aistudio.google.com

---


## 🎯 Future Improvements

- Push Notifications
- Task Reminders
- AI Task Scheduling
- Cloud Sync for Notes
- Voice Assistant
- Calendar Integration
- Team Collaboration



