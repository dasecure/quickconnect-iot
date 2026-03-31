# How to Upload QuickConnect IoT to GitHub

## ✅ Files Already Created

I've created these files in your project:

- ✅ README.md - Professional documentation
- ✅ LICENSE - MIT License
- ✅ .gitignore - Git ignore file
- ✅ install.sh - Automated installer
- ✅ All other project files

All files are already configured with your username: **dasecure**

---

## 🚀 Upload Steps (5 Minutes)

### Step 1: Create GitHub Repository

1. Open your browser
2. Go to: **https://github.com/new**
3. Fill in:
   - Repository name: `quickconnect-iot`
   - Description: `Seamless Raspberry Pi provisioning via iOS`
   - **Public** repository
   - DON'T check any boxes (no README, .gitignore, or license)
4. Click **"Create repository"**

### Step 2: Open Terminal in Your Project

```bash
# Navigate to your QuickConnect project folder
cd /path/to/QuickConnectIoT

# (Or if you're already in Xcode, go to Terminal and cd to project)
```

### Step 3: Initialize Git

```bash
# Initialize git repository
git init

# Add all files
git add .

# Create first commit
git commit -m "Initial commit: QuickConnect IoT v1.0"
```

### Step 4: Connect to GitHub

```bash
# Add your GitHub repository as remote
git remote add origin https://github.com/dasecure/quickconnect-iot.git

# Set branch name to main
git branch -M main
```

### Step 5: Push to GitHub

```bash
# Push your code
git push -u origin main
```

**If it asks for authentication:**
- Username: `dasecure`
- Password: Use a **Personal Access Token** (not your GitHub password)

---

## 🔑 If You Need Authentication

### Create Personal Access Token:

1. Go to: **https://github.com/settings/tokens**
2. Click **"Generate new token"** → **"Generate new token (classic)"**
3. Name: `QuickConnect IoT`
4. Select scopes: ✅ **repo** (all permissions)
5. Click **"Generate token"**
6. **Copy the token** (you won't see it again!)

### Use Token When Pushing:

```bash
git push -u origin main

# When prompted:
# Username: dasecure
# Password: [paste your token here]
```

---

## 🎉 Done!

Your repository will be live at:
**https://github.com/dasecure/quickconnect-iot**

---

## 📦 What Users Will See

After upload, users can install with:

```bash
curl -sSL https://raw.githubusercontent.com/dasecure/quickconnect-iot/main/install.sh | sudo bash
```

---

## 🔄 Future Updates

When you make changes:

```bash
# Add changed files
git add .

# Commit changes
git commit -m "Description of changes"

# Push to GitHub
git push
```

---

## ❓ Troubleshooting

### "fatal: not a git repository"
```bash
# Make sure you're in the project directory
cd /path/to/QuickConnectIoT
git init
```

### "authentication failed"
- Use a Personal Access Token, not your GitHub password
- Token must have `repo` permissions

### "remote origin already exists"
```bash
# Remove old remote and add new one
git remote remove origin
git remote add origin https://github.com/dasecure/quickconnect-iot.git
```

---

## 🎯 Quick Commands Summary

```bash
# 1. Navigate to project
cd /path/to/QuickConnectIoT

# 2. Initialize git
git init
git add .
git commit -m "Initial commit: QuickConnect IoT v1.0"

# 3. Connect to GitHub
git remote add origin https://github.com/dasecure/quickconnect-iot.git
git branch -M main

# 4. Push
git push -u origin main
```

---

**That's it! Your QuickConnect IoT will be on GitHub!** 🚀

Visit: https://github.com/dasecure/quickconnect-iot

