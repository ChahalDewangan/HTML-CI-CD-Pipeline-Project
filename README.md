# 🚀 HTML CI/CD Pipeline Project
### Jenkins + Docker + GitHub | Resume-Ready DevOps Project

---

## 📌 Project Overview

This project demonstrates a **complete CI/CD pipeline** that automatically:
1. Detects a code push to GitHub
2. Triggers Jenkins via a webhook
3. Builds a Docker image of your HTML app
4. Pushes the image to DockerHub
5. Deploys the container on your server
6. Runs a health check to confirm the app is live

**Tech Stack:** GitHub · Jenkins · Docker · Nginx · DockerHub · Linux (Ubuntu)

---

## 🗂 Project Structure

```
html-cicd-project/
├── index.html        ← Your web application (simple HTML/CSS)
├── Dockerfile        ← Packages app into an Nginx Docker image
├── Jenkinsfile       ← Defines all 7 pipeline stages
├── .gitignore        ← Git ignore rules
├── .dockerignore     ← Docker build context ignore rules
└── README.md         ← This file
```

---

## 🔧 STEP-BY-STEP SETUP GUIDE

---

### STEP 1 — Create a GitHub Repository

1. Go to [github.com](https://github.com) and log in
2. Click **New Repository**
3. Name it: `html-cicd-pipeline`
4. Set visibility: **Public** (so Jenkins can clone it without credentials)
5. Click **Create Repository**
6. On your local machine, clone the repo:
   ```bash
   git clone https://github.com/YOUR_USERNAME/html-cicd-pipeline.git
   cd html-cicd-pipeline
   ```
7. Copy all project files into this folder, then:
   ```bash
   git add .
   git commit -m "initial commit: add HTML app, Dockerfile, Jenkinsfile"
   git push origin main
   ```

---

### STEP 2 — Set Up a Server (AWS EC2 or Any Linux VM)

Create a **Ubuntu 22.04** server (AWS EC2 t2.medium recommended).

**Required open ports** (Security Group / Firewall):
| Port | Purpose |
|------|---------|
| 22   | SSH access |
| 8080 | Jenkins Web UI |
| 8090 | Your deployed HTML app |

SSH into your server:
```bash
ssh -i your-key.pem ubuntu@YOUR_SERVER_IP
```

---

### STEP 3 — Install Java (Jenkins requires it)

```bash
sudo apt update
sudo apt install -y fontconfig openjdk-17-jre
java -version   # Should print: openjdk 17.x.x
```

---

### STEP 4 — Install Jenkins

```bash
# Add Jenkins repository key
sudo wget -O /usr/share/keyrings/jenkins-keyring.asc \
  https://pkg.jenkins.io/debian-stable/jenkins.io-2023.key

# Add Jenkins apt repository
echo "deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc] \
  https://pkg.jenkins.io/debian-stable binary/" | \
  sudo tee /etc/apt/sources.list.d/jenkins.list > /dev/null

# Install Jenkins
sudo apt update
sudo apt install -y jenkins

# Start and enable Jenkins
sudo systemctl start jenkins
sudo systemctl enable jenkins
sudo systemctl status jenkins   # Should show: active (running)
```

**Get the initial admin password:**
```bash
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
```

Open Jenkins in your browser: `http://YOUR_SERVER_IP:8080`
- Paste the password
- Select **Install suggested plugins**
- Create admin user: username `admin`, password `admin`
- Click **Start Using Jenkins**

---

### STEP 5 — Install Docker on the Server

```bash
# Install Docker
sudo apt install -y docker.io

# Start Docker
sudo systemctl start docker
sudo systemctl enable docker

# IMPORTANT: Add jenkins user to docker group
# (so Jenkins can run docker commands without sudo)
sudo usermod -aG docker jenkins

# Also add your ubuntu user
sudo usermod -aG docker ubuntu

# Restart Jenkins to apply group changes
sudo systemctl restart jenkins

# Verify Docker is working
docker --version
```

---

### STEP 6 — Create a DockerHub Account & Repository

1. Go to [hub.docker.com](https://hub.docker.com) and create a free account
2. Create a new repository called `html-cicd-app`
3. Note your username — you'll use it in the Jenkinsfile

---

### STEP 7 — Add DockerHub Credentials to Jenkins

1. Open Jenkins → Click **Manage Jenkins**
2. Click **Credentials** → **Global** → **Add Credentials**
3. Fill in:
   - Kind: `Username with password`
   - Username: `your-dockerhub-username`
   - Password: `your-dockerhub-password`
   - ID: `dockerhub-credentials`  ← **must match exactly**
   - Description: `DockerHub Credentials`
4. Click **Create**

---

### STEP 8 — Update Jenkinsfile with Your Details

Open `Jenkinsfile` and update **line 12**:
```groovy
DOCKER_USERNAME = "your-dockerhub-username"   // ← Change this
```

Then push to GitHub:
```bash
git add Jenkinsfile
git commit -m "update DockerHub username in Jenkinsfile"
git push origin main
```

---

### STEP 9 — Create the Jenkins Pipeline Job

1. Open Jenkins → Click **New Item**
2. Enter name: `html-cicd-pipeline`
3. Select **Pipeline** → Click **OK**
4. Under **General**:
   - Check ✅ `GitHub project`
   - Project URL: `https://github.com/YOUR_USERNAME/html-cicd-pipeline`
5. Under **Build Triggers**:
   - Check ✅ `GitHub hook trigger for GITScm polling`
6. Under **Pipeline**:
   - Definition: `Pipeline script from SCM`
   - SCM: `Git`
   - Repository URL: `https://github.com/YOUR_USERNAME/html-cicd-pipeline.git`
   - Credentials: `None` (public repo)
   - Branch: `*/main`
   - Script Path: `Jenkinsfile`
7. Click **Save**
8. Click **Build Now** to test the pipeline manually ✅

---

### STEP 10 — Set Up GitHub Webhook (Auto Trigger)

This makes Jenkins run automatically on every `git push`.

1. Go to your GitHub repository
2. Click **Settings** → **Webhooks** → **Add webhook**
3. Fill in:
   - Payload URL: `http://YOUR_SERVER_IP:8080/github-webhook/`
   - Content type: `application/json`
   - Which events: `Just the push event`
   - Active: ✅ checked
4. Click **Add webhook**

**Test it:** Make a small change to `index.html`, push to GitHub, and watch Jenkins trigger automatically!

---

## ✅ Verify Everything Works

| What to Check | How |
|--------------|-----|
| Jenkins pipeline ran | Open Jenkins → your job → see green stages |
| Docker image on DockerHub | Login to hub.docker.com → your repo |
| App is live | Open browser → `http://YOUR_SERVER_IP:8090` |
| Auto-trigger works | Push a change to GitHub → Jenkins auto-starts |

---

## 🎤 How to Explain This on Your Resume

**Resume bullet points:**
- Designed and implemented an end-to-end CI/CD pipeline using Jenkins, Docker, and GitHub with automated webhook triggers
- Containerized a web application using Docker and Nginx; pushed versioned images to DockerHub registry
- Automated build, test, and deployment stages using a declarative Jenkinsfile with 7 pipeline stages
- Reduced manual deployment effort to zero through GitHub webhook integration with Jenkins

**Interview talking points:**
1. "When a developer pushes code to GitHub, a webhook fires and triggers my Jenkins pipeline automatically"
2. "Jenkins pulls the code, builds a Docker image tagged with the build number, and pushes it to DockerHub"
3. "The old container is stopped and replaced with the new one — zero downtime rolling approach"
4. "I used DockerHub as my image registry so images are versioned — I can roll back anytime"

---

## 🌱 Possible Enhancements (add these to grow the project)

- Add **SonarQube** for code quality analysis
- Add **Email/Slack notifications** on build status
- Add **staging environment** before production deploy
- Use **Docker Compose** for multi-container apps
- Add **Ansible** for multi-server deployments
- Use **Kubernetes** for container orchestration

---

## 📄 License
MIT — Free to use, modify, and showcase.
