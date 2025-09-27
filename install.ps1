# StockFlow Installation Script
Write-Host "Installing StockFlow Application..." -ForegroundColor Green

# Check if Node.js is installed
try {
     = node --version
    Write-Host "Node.js version: " -ForegroundColor Green
} catch {
    Write-Host "Error: Node.js is not installed. Please install Node.js first." -ForegroundColor Red
    exit 1
}

# Check if npm is installed
try {
     = npm --version
    Write-Host "npm version: " -ForegroundColor Green
} catch {
    Write-Host "Error: npm is not installed." -ForegroundColor Red
    exit 1
}

# Install dependencies
Write-Host "Installing main dependencies..." -ForegroundColor Yellow
npm install

# Create functions directory and install dependencies
Write-Host "Setting up Cloud Functions..." -ForegroundColor Yellow

# Create functions/package.json
@'
{
  "name": "functions",
  "description": "Cloud Functions for StockFlow",
  "scripts": {
    "serve": "firebase emulators:start --only functions",
    "shell": "firebase functions:shell",
    "start": "npm run shell",
    "deploy": "firebase deploy --only functions",
    "logs": "firebase functions:log"
  },
  "engines": {
    "node": "18"
  },
  "main": "index.js",
  "dependencies": {
    "firebase-admin": "^11.0.0",
    "firebase-functions": "^4.0.0",
    "@sendgrid/mail": "^7.7.0"
  },
  "devDependencies": {
    "firebase-functions-test": "^3.0.0"
  },
  "private": true
}
'@ | Out-File -FilePath "functions/package.json" -Encoding UTF8

# Install functions dependencies
Set-Location functions
npm install
Set-Location ..

# Create environment file template
@'
# Firebase Configuration
NEXT_PUBLIC_FIREBASE_API_KEY=your_api_key_here
NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN=your_project_id.firebaseapp.com
NEXT_PUBLIC_FIREBASE_PROJECT_ID=your_project_id
NEXT_PUBLIC_FIREBASE_STORAGE_BUCKET=your_project_id.appspot.com
NEXT_PUBLIC_FIREBASE_MESSAGING_SENDER_ID=your_sender_id
NEXT_PUBLIC_FIREBASE_APP_ID=your_app_id

# Optional: SendGrid for email notifications
SENDGRID_API_KEY=your_sendgrid_key_here
'@ | Out-File -FilePath ".env.local.example" -Encoding UTF8

# Create styles/globals.css
@'
@tailwind base;
@tailwind components;
@tailwind utilities;

body {
  margin: 0;
  font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', 'Roboto', 'Oxygen',
    'Ubuntu', 'Cantarell', 'Fira Sans', 'Droid Sans', 'Helvetica Neue',
    sans-serif;
  -webkit-font-smoothing: antialiased;
  -moz-osx-font-smoothing: grayscale;
}

code {
  font-family: source-code-pro, Menlo, Monaco, Consolas, 'Courier New',
    monospace;
}

.loading-spinner {
  border: 4px solid #f3f3f3;
  border-top: 4px solid #3498db;
  border-radius: 50%;
  width: 40px;
  height: 40px;
  animation: spin 2s linear infinite;
}

@keyframes spin {
  0% { transform: rotate(0deg); }
  100% { transform: rotate(360deg); }
}
'@ | Out-File -FilePath "styles/globals.css" -Encoding UTF8

# Create firestore.rules
@'
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && (request.auth.uid == userId || get(/databases//documents/users/).data.role == 'manager');
    }

    match /inventory/{itemId} {
      allow read: if request.auth != null;
      allow write: if false;
    }

    match /allocations/{allocId} {
      allow read: if request.auth != null && (resource.data.from == request.auth.uid || resource.data.to == request.auth.uid);
      allow write: if false;
    }
    
    match /notifications/{notificationId} {
      allow read: if request.auth != null && resource.data.to == request.auth.uid;
      allow write: if false;
    }
  }
}
'@ | Out-File -FilePath "firestore.rules" -Encoding UTF8

# Create README.md
@'
# StockFlow  Inventory Management System

A comprehensive inventory tracking SPA with role-based access control.

## Features

- **Role Hierarchy**: Manager  Warehouse  Team Leader  Captain  Sales Rep
- **Inventory Management**: Track items with serial numbers
- **Allocation Workflow**: Request/accept stock transfers
- **Bulk Import**: Excel-based inventory upload
- **Real-time Notifications**: In-app and email alerts
- **Security**: Firebase Auth + Firestore Rules

## Quick Start

1. **Clone and setup**:
\\\ash
# Install dependencies
npm install

# Setup Firebase functions
cd functions && npm install && cd ..
\\\

2. **Firebase Configuration**:
   - Create a Firebase project
   - Enable Authentication (Email/Password)
   - Enable Firestore Database
   - Enable Cloud Functions
   - Copy \.env.local.example\ to \.env.local\ and add your Firebase config

3. **Deploy**:
\\\ash
# Deploy security rules
firebase deploy --only firestore:rules

# Deploy functions
firebase deploy --only functions

# Run development server
npm run dev
\\\

## Project Structure

\\\
stockflow-app/
 pages/                 # Next.js pages
    admin/            # Admin-only pages
    _app.js          # App wrapper
 src/
    components/       # React components
    firebase/        # Firebase configuration
 functions/           # Cloud Functions
 styles/             # Global styles
 public/             # Static assets
\\\

## Available Scripts

- \
pm run dev\ - Start development server
- \
pm run build\ - Build for production
- \
pm run start\ - Start production server
- \
pm run functions\ - Start functions emulator

## Role Permissions

- **Manager**: Full access, can create warehouses, bulk import
- **Warehouse**: Manage inventory, create team leaders
- **Team Leader**: Manage team inventory, create captains
- **Captain**: Manage sales reps, allocate stock
- **Sales Rep**: View own inventory, accept allocations
'@ | Out-File -FilePath "README.md" -Encoding UTF8

Write-Host "Installation completed successfully!" -ForegroundColor Green
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "1. Configure your Firebase project" -ForegroundColor White
Write-Host "2. Update .env.local with your Firebase config" -ForegroundColor White
Write-Host "3. Run 'npm run dev' to start development" -ForegroundColor White
Write-Host "4. Deploy Cloud Functions: 'firebase deploy --only functions'" -ForegroundColor White
