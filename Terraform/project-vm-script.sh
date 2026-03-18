#!/bin/bash
# project-vm-script.sh
# Automated deployment script for the Project Server (lifestyleapp)
# Installs MariaDB, JDK 21.0.7 (+ JDK 17.0.17 for Gradle toolchain), Git
# Clones repo, builds with Gradle (compile, test, checkstyle), starts app on port 8081

# ===== Redirect all output to /var/log/server.log =====
# This captures everything (stdout + stderr) to the log file AND the console
exec > >(tee -a /var/log/server.log) 2>&1

echo "===== Project Server Deployment Started: $(date) ====="

# ==============================================================================
# 1. SYSTEM UPDATE
# ==============================================================================
echo "===== Updating system packages ====="
sudo dnf upgrade -y --exclude=WALinuxAgent*

# ==============================================================================
# 2. INSTALL DEPENDENCIES (MariaDB, Git)
# ==============================================================================
echo "===== Installing MariaDB and Git ====="
sudo dnf install -y mariadb-server git

# Enable and start MariaDB so it persists across reboots
sudo systemctl enable mariadb
sudo systemctl start mariadb

# Verify MariaDB is running
echo "===== Verifying MariaDB ====="
sudo systemctl status mariadb --no-pager

# ==============================================================================
# 3. CONFIGURE DATABASE
# ==============================================================================
echo "===== Configuring MariaDB database ====="
sudo mysql -e "CREATE DATABASE IF NOT EXISTS lifestyleapp;"
sudo mysql -e "ALTER USER 'root'@'localhost' IDENTIFIED BY 'comsc';"
sudo mysql -u root -pcomsc -e "GRANT ALL PRIVILEGES ON lifestyleapp.* TO 'root'@'localhost';"
sudo mysql -u root -pcomsc -e "FLUSH PRIVILEGES;"

# Verify database was created
echo "===== Verifying database ====="
sudo mysql -u root -pcomsc -e "SHOW DATABASES;" | grep lifestyleapp

# ==============================================================================
# 4. INSTALL JDK 21.0.7 (required by assessment into /opt/java/)
# ==============================================================================
echo "===== Installing JDK 21.0.7 ====="
sudo mkdir -p /opt/java

curl -L -o /tmp/jdk-21.tar.gz https://github.com/adoptium/temurin21-binaries/releases/download/jdk-21.0.7%2B6/OpenJDK21U-jdk_x64_linux_hotspot_21.0.7_6.tar.gz
sudo tar -xzf /tmp/jdk-21.tar.gz -C /opt/java/

# Verify JDK 21 extracted correctly
echo "===== JDK 21 Version ====="
/opt/java/jdk-21.0.7+6/bin/java -version

# ==============================================================================
# 5. INSTALL JDK 17.0.17 (needed by Gradle toolchain for compilation)
#    The app's build.gradle targets JDK 17 via toolchain resolution.
#    Gradle (running on JDK 21) auto-detects JDK 17 in /opt/java/ and uses it.
# ==============================================================================
echo "===== Installing JDK 17.0.17 ====="
curl -L -o /tmp/jdk-17.tar.gz https://github.com/adoptium/temurin17-binaries/releases/download/jdk-17.0.17%2B10/OpenJDK17U-jdk_x64_linux_hotspot_17.0.17_10.tar.gz
sudo tar -xzf /tmp/jdk-17.tar.gz -C /opt/java/

# Verify JDK 17 extracted correctly
echo "===== JDK 17 Version ====="
/opt/java/jdk-17.0.17+10/bin/java -version

# ==============================================================================
# 6. SET JAVA ENVIRONMENT VARIABLES
#    JAVA_HOME points to JDK 21 which runs Gradle itself.
#    Gradle toolchain auto-detects JDK 17 in /opt/java/ for compilation.
# ==============================================================================
echo "===== Setting JAVA_HOME ====="
export JAVA_HOME=/opt/java/jdk-21.0.7+6
export PATH=$JAVA_HOME/bin:$PATH

# Persist across reboots
echo "export JAVA_HOME=/opt/java/jdk-21.0.7+6" | sudo tee /etc/profile.d/java.sh
echo "export PATH=\$JAVA_HOME/bin:\$PATH" | sudo tee -a /etc/profile.d/java.sh

# Verify active Java version
echo "===== Active Java Version ====="
java -version

# ==============================================================================
# 7. SET UP SSH DEPLOYMENT KEY FOR GITLAB ACCESS
# ==============================================================================
echo "===== Setting up SSH deployment key ====="
sudo mkdir -p /root/.ssh
sudo chmod 700 /root/.ssh

# Write the deployment private key (generated via ssh-keygen, added to GitLab)
sudo cat <<'EOF' > /root/.ssh/deploy_key
-----BEGIN OPENSSH PRIVATE KEY-----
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
JDS/LWIK+z9VAAAACHNjdGhvQFBDAQI=
-----END OPENSSH PRIVATE KEY-----
EOF

# Secure permissions on the private key (600 = owner read/write only)
sudo chmod 600 /root/.ssh/deploy_key

# Add GitLab host key to known_hosts to avoid interactive prompt
sudo ssh-keyscan git.cardiff.ac.uk >> /root/.ssh/known_hosts
sudo chmod 644 /root/.ssh/known_hosts

# ==============================================================================
# 8. CLONE THE REPOSITORY
# ==============================================================================
echo "===== Cloning repository ====="
sudo rm -rf /opt/app
sudo GIT_SSH_COMMAND="ssh -i /root/.ssh/deploy_key -o StrictHostKeyChecking=no" git clone git@git.cardiff.ac.uk:C24053582/team_13_lifestyle_app.git /opt/app

# Verify clone succeeded
if [ ! -d /opt/app ]; then
    echo "ERROR: Repository clone failed!"
    exit 1
fi

cd /opt/app

# Make Gradle wrapper executable
chmod +x gradlew

# ==============================================================================
# 9. BUILD THE APPLICATION (compile + test + checkstyle)
# ==============================================================================
# Run full build which includes compilation and JUnit tests
echo "===== Building and Testing the application ====="
./gradlew build --info || true

# Run CheckStyle inspection separately for clear logging
echo "===== Running CheckStyle Inspection ====="
./gradlew checkstyleMain --info || true

# Log CheckStyle violated rules summary
echo "===== CheckStyle Violated Rules ====="
if [ -f build/reports/checkstyle/main.xml ]; then
    sed -n 's/.*source="\([^"]*\)".*/\1/p' build/reports/checkstyle/main.xml | sort -u
    echo "CheckStyle report generated at build/reports/checkstyle/main.xml"
else
    echo "No CheckStyle report found"
fi

# Log JUnit test results summary
echo "===== JUnit Test Results Summary ====="
if [ -d build/test-results/test ]; then
    grep -r 'testcase' build/test-results/test/*.xml || true
    echo "JUnit reports generated at build/reports/tests/test/index.html"
fi

# ==============================================================================
# 10. CONFIGURE FIREWALL (specific ports only — no chmod 777, no disabling)
# ==============================================================================
echo "===== Configuring firewall ====="
sudo dnf install -y firewalld
sudo systemctl enable firewalld
sudo systemctl start firewalld

# Only open port 8081 for the application
sudo firewall-cmd --permanent --add-port=8081/tcp
sudo firewall-cmd --reload

# Verify firewall rules
echo "===== Firewall rules ====="
sudo firewall-cmd --list-all

# ==============================================================================
# 11. START THE APPLICATION
# ==============================================================================
# Stop any existing instance
echo "===== Stopping any existing application ====="
sudo pkill -f 'java -jar' || true
sleep 2

# Start the Spring Boot JAR on port 8081 in the background
echo "===== Starting the application on port 8081 ====="
nohup java -jar /opt/app/build/libs/*.jar --server.port=8081 >> /var/log/server.log 2>&1 &

# Wait for Spring Boot to initialise and create database tables
echo "Waiting 30 seconds for application to start..."
sleep 30

# Verify the application is responding
echo "===== Verifying application is running ====="
curl -sk -o /dev/null -w "HTTP Status: %{http_code}\n" https://localhost:8081



# Final verification
echo "===== Final Verification ====="
echo "MariaDB status:"
sudo systemctl is-active mariadb
echo "Java version:"
java -version
echo "Application process:"
ps aux | grep 'java -jar' | grep -v grep
echo "Firewall port 8081:"
sudo firewall-cmd --query-port=8081/tcp

echo "===== Project Server Deployment Complete: $(date) ====="