#!/bin/bash
# jenkins-vm-script.sh
# Automated provisioning script for the Jenkins CI/CD server
# Installs: MariaDB, JRE 21, 3x JDK versions, 3x Gradle versions, Git, Jenkins
# Jenkins runs as a system service on port 8080
# The Spring Boot app (deployed via Jenkins pipeline) runs on port 8081

# Log all output to /var/log/server.log
exec > >(tee -a /var/log/server.log) 2>&1

echo "===== Jenkins Server Deployment Started: $(date) ====="


# ==============================================================================
# 1. SYSTEM UPDATE AND PREREQUISITES
# ==============================================================================
echo "===== Updating system packages ====="
sudo dnf upgrade -y --exclude=WALinuxAgent*

# Install required tools (unzip needed for Gradle, git needed for Jenkins Git plugin)
echo "===== Installing prerequisites ====="
sudo dnf install -y git curl tar wget unzip fontconfig


# ==============================================================================
# 2. MARIADB INSTALLATION AND CONFIGURATION
# ==============================================================================
echo "===== Installing MariaDB ====="
sudo dnf install -y mariadb-server

# Enable and start so it survives reboots
sudo systemctl enable mariadb
sudo systemctl start mariadb

# Verify MariaDB is running
echo "===== Verifying MariaDB ====="
sudo systemctl status mariadb --no-pager

# Create database and set root password (match application.properties)
echo "===== Configuring database ====="
sudo mysql -e "CREATE DATABASE IF NOT EXISTS lifestyleapp;"
sudo mysql -e "ALTER USER 'root'@'localhost' IDENTIFIED BY 'comsc';"
sudo mysql -u root -pcomsc -e "GRANT ALL PRIVILEGES ON lifestyleapp.* TO 'root'@'localhost';"
sudo mysql -u root -pcomsc -e "FLUSH PRIVILEGES;"

# Note: Test data is NOT loaded here because the database tables are created
# by Spring Boot / Hibernate when the app first starts. Test data will be loaded
# after the Jenkins pipeline deploys and starts the application.

# Prepare server.log with correct permissions for Jenkins to write to
sudo touch /var/log/server.log
sudo chmod 666 /var/log/server.log


# ==============================================================================
# 3. JAVA INSTALLATIONS
# ==============================================================================

# Install JRE 21 via system package manager (REQUIRED before installing Jenkins)
echo "===== Installing JRE 21 (system package manager) ====="
sudo dnf install -y java-21-openjdk

# Verify system JRE
echo "===== Verifying system JRE ====="
java -version

# Create /opt/java/ directory for JDK installations
echo "===== Installing JDK versions into /opt/java/ ====="
sudo mkdir -p /opt/java

# --- JDK 17.0.17 (used by lifestyleapp's Gradle toolchain for compilation) ---
# Note: Adoptium build is +10 (not +6)
echo "===== Installing JDK 17.0.17 ====="
curl -L -o /tmp/jdk-17.tar.gz \
    https://github.com/adoptium/temurin17-binaries/releases/download/jdk-17.0.17%2B10/OpenJDK17U-jdk_x64_linux_hotspot_17.0.17_10.tar.gz
sudo tar -xzf /tmp/jdk-17.tar.gz -C /opt/java/
echo "JDK 17 installed:"
/opt/java/jdk-17.0.17+10/bin/java -version

# --- JDK 21.0.7 ---
echo "===== Installing JDK 21.0.7 ====="
curl -L -o /tmp/jdk-21.tar.gz \
    https://github.com/adoptium/temurin21-binaries/releases/download/jdk-21.0.7%2B6/OpenJDK21U-jdk_x64_linux_hotspot_21.0.7_6.tar.gz
sudo tar -xzf /tmp/jdk-21.tar.gz -C /opt/java/
echo "JDK 21 installed:"
/opt/java/jdk-21.0.7+6/bin/java -version

# --- JDK 25.0.1 (Oracle OpenJDK - not available on Adoptium) ---
echo "===== Installing JDK 25.0.1 ====="
curl -L -o /tmp/jdk-25.tar.gz \
    https://download.oracle.com/java/25/archive/jdk-25.0.1_linux-x64_bin.tar.gz
sudo tar -xzf /tmp/jdk-25.tar.gz -C /opt/java/
echo "JDK 25 installed:"
/opt/java/jdk-25.0.1/bin/java -version

# Verify all three are present
echo "===== Verifying JDK installations ====="
ls -la /opt/java/


# ==============================================================================
# 4. GRADLE INSTALLATIONS
# ==============================================================================
echo "===== Installing Gradle versions into /opt/gradle/ ====="
sudo mkdir -p /opt/gradle

# --- Gradle 8.13 ---
echo "===== Installing Gradle 8.13 ====="
curl -L -o /tmp/gradle-8.13.zip \
    https://services.gradle.org/distributions/gradle-8.13-bin.zip
sudo unzip -q /tmp/gradle-8.13.zip -d /opt/gradle/
echo "Gradle 8.13 installed:"
/opt/gradle/gradle-8.13/bin/gradle --version

# --- Gradle 8.14.3 ---
echo "===== Installing Gradle 8.14.3 ====="
curl -L -o /tmp/gradle-8.14.3.zip \
    https://services.gradle.org/distributions/gradle-8.14.3-bin.zip
sudo unzip -q /tmp/gradle-8.14.3.zip -d /opt/gradle/
echo "Gradle 8.14.3 installed:"
/opt/gradle/gradle-8.14.3/bin/gradle --version

# --- Gradle 9.2.1 ---
echo "===== Installing Gradle 9.2.1 ====="
curl -L -o /tmp/gradle-9.2.1.zip \
    https://services.gradle.org/distributions/gradle-9.2.1-bin.zip
sudo unzip -q /tmp/gradle-9.2.1.zip -d /opt/gradle/
echo "Gradle 9.2.1 installed:"
/opt/gradle/gradle-9.2.1/bin/gradle --version

# Verify all three are present
echo "===== Verifying Gradle installations ====="
ls -la /opt/gradle/


# ==============================================================================
# 5. JENKINS INSTALLATION
# ==============================================================================
echo "===== Installing Jenkins ====="

# Add Jenkins LTS repository
sudo curl -sL https://pkg.jenkins.io/rpm-stable/jenkins.repo -o /etc/yum.repos.d/jenkins.repo

# Import Jenkins GPG key
sudo rpm --import https://pkg.jenkins.io/rpm-stable/jenkins.io-2023.key

# Install Jenkins
sudo dnf install -y jenkins

# Enable Jenkins to start on boot (survives reboots as required)
echo "===== Enabling and starting Jenkins ====="
sudo systemctl enable jenkins
sudo systemctl start jenkins

# Verify Jenkins is running
echo "===== Verifying Jenkins ====="
sudo systemctl status jenkins --no-pager


# ==============================================================================
# 6. SSH CONFIGURATION FOR GITLAB ACCESS
# (Must be AFTER Jenkins install so the jenkins user exists)
# ==============================================================================
echo "===== Configuring SSH for Jenkins ====="

# Add GitLab host key to current user's known_hosts
mkdir -p ~/.ssh
touch ~/.ssh/known_hosts
ssh-keyscan git.cardiff.ac.uk >> ~/.ssh/known_hosts
chmod 644 ~/.ssh/known_hosts

# Copy known_hosts to Jenkins' SSH directory so Jenkins can access GitLab
sudo mkdir -p /var/lib/jenkins/.ssh
sudo cp ~/.ssh/known_hosts /var/lib/jenkins/.ssh/

# Generate SSH deploy key for Jenkins to clone the GitLab repository
# The public key must be added to GitLab > Repository > Deploy Keys
echo "===== Generating SSH deploy key ====="
sudo ssh-keygen -t ed25519 -f /var/lib/jenkins/.ssh/deploy_key -N "" -C "jenkins-deploy"

# Set correct ownership and permissions on all Jenkins SSH files
sudo chown -R jenkins:jenkins /var/lib/jenkins/.ssh
sudo chmod 700 /var/lib/jenkins/.ssh
sudo chmod 600 /var/lib/jenkins/.ssh/deploy_key
sudo chmod 644 /var/lib/jenkins/.ssh/deploy_key.pub
sudo chmod 644 /var/lib/jenkins/.ssh/known_hosts

# Display the public key so it can be added to GitLab Deploy Keys
echo "===== Deploy Key Public Key (add to GitLab) ====="
echo "Copy the following public key and add it as a Deploy Key in GitLab:"
echo "  GitLab > Your Repository > Settings > Repository > Deploy Keys"
echo ""
sudo cat /var/lib/jenkins/.ssh/deploy_key.pub
echo ""

# Display the private key so it can be pasted into Jenkins credentials
echo "===== Deploy Key Private Key (paste into Jenkins credentials) ====="
echo "Copy the following private key (including BEGIN/END markers) and paste"
echo "it into Jenkins > Credentials > SSH Username with Private Key:"
echo ""
sudo cat /var/lib/jenkins/.ssh/deploy_key
echo ""


# ==============================================================================
# 7. FIREWALL CONFIGURATION
# (Only open specific ports - no disabling firewall or chmod 777)
# ==============================================================================
echo "===== Configuring firewall ====="
sudo dnf install -y firewalld
sudo systemctl enable firewalld
sudo systemctl start firewalld

# Open port 8080 for Jenkins web UI
sudo firewall-cmd --permanent --add-port=8080/tcp

# Open port 8081 for the Spring Boot app (deployed via Jenkins pipeline)
sudo firewall-cmd --permanent --add-port=8081/tcp

sudo firewall-cmd --reload

# Verify firewall rules
echo "===== Firewall rules ====="
sudo firewall-cmd --list-all


# ==============================================================================
# 8. WAIT FOR JENKINS AND DISPLAY ADMIN PASSWORD
# ==============================================================================
echo "===== Waiting for Jenkins to be ready ====="
for i in $(seq 1 30); do
    if curl -s -o /dev/null -w "%{http_code}" http://localhost:8080 | grep -q "200\|403"; then
        echo "Jenkins is up and ready!"
        break
    fi
    echo "Waiting for Jenkins... attempt $i/30"
    sleep 10
done

# Display the initial admin password for the examiner
echo "===== Jenkins Initial Admin Password ====="
sudo cat /var/lib/jenkins/secrets/initialAdminPassword


# ==============================================================================
# 9. CLEANUP
# ==============================================================================
echo "===== Cleaning up temporary files ====="
rm -f /tmp/jdk-*.tar.gz
rm -f /tmp/gradle-*.zip

echo "===== Jenkins Server Deployment Complete: $(date) ====="