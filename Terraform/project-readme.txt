================================================================================
PROJECT SERVER README - CM6212 DevOps Individual CI/CD Pipeline
Student: Steffan (C24053582) | Team 13 - LifestyleApp
================================================================================


================================================================================
# Step-by-Step Deployment Guide (for Examiner)
================================================================================

This guide assumes Terraform is installed and Azure DevTest Labs is
configured with no existing instances. All commands and values below are
copy-paste ready to eliminate potential typing errors.

Step 1: Run Terraform Apply
   Open a terminal in the Terraform directory and run:

      terraform apply -auto-approve

   Wait approximately 20 minutes for both VMs to provision.
   SUCCESS CHECKPOINT: Output shows "Apply complete! Resources: 2 added, 0 changed, 0 destroyed"

Step 2: Retrieve the Project Server IP
   After terraform apply completes, the Project server IP is displayed in
   the Terraform output. You can also retrieve it at any time by running:

      terraform output project_server_ip

Step 3: Wait for Provisioning to Complete
   The shell script (project-vm-script.sh) runs automatically on first
   boot via Azure custom data. This takes approximately 15-20 minutes
   after terraform apply finishes. You do not need to SSH in; the entire
   deployment is fully automated.
   SUCCESS CHECKPOINT: When provisioning is complete, the script outputs:
      ===== Project Server Deployment Complete: <date> =====

Step 4: Verify the Application Is Running
   Open a browser and navigate to:

      https://<PROJECT_SERVER_IP>:8081

   Accept the self-signed certificate warning (click Advanced > Proceed).
   SUCCESS CHECKPOINT: The LifestyleApp login/home page loads successfully.

   NOTE: The application uses HTTPS with a self-signed certificate because
   Spring Boot is configured for secure transport. A self-signed certificate
   is appropriate for this assessment environment where a CA-signed
   certificate is not required.

Step 5: Exercise the Database Layer
   Log in to the application and navigate to the Exercises page.
   SUCCESS CHECKPOINT: Pre-loaded exercise data is displayed, confirming
   that MariaDB is running and the data.sql seed data was inserted
   successfully. You can create, retrieve, or modify a record to further
   exercise the database layer.


================================================================================
# Video Timestamps & Signposted Sections
================================================================================

Section 1 - Terraform Apply & Deployment          : 0m00s - XXmXXs
   SUCCESS CHECKPOINT: terraform apply completes with "Apply complete"
   RATIONALE: Terraform automates cloud VM provisioning on Azure DevTest
   Labs, ensuring repeatable, consistent infrastructure deployment.

Section 2 - SSH into Project Server                : XXmXXs
   SUCCESS CHECKPOINT: Successful SSH connection to the Project VM.

Section 3 - Provisioning Progress                  : XXmXXs - XXmXXs
   SUCCESS CHECKPOINT: Shell script output shows each stage completing,
   ending with the "Deployment Complete" message.
   RATIONALE: A single idempotent shell script automates the entire stack
   (OS packages, JDK, MariaDB, Git clone, Gradle build, app deployment)
   to eliminate manual configuration drift.

Section 4 - JDK Verification                      : XXmXXs
   SUCCESS CHECKPOINT: /opt/java/jdk-21.0.7+6 directory exists.
   SUCCESS CHECKPOINT: java -version reports 21.0.7
   RATIONALE: JDK 21.0.7+6 is installed to /opt/java as per lab sheet
   requirements, with JAVA_HOME and PATH set in /etc/profile.d/ for
   persistence across sessions and reboots.

Section 5 - Application Running on Port 8081      : XXmXXs
   SUCCESS CHECKPOINT: Browser navigates to https://<IP>:8081 and loads
   the LifestyleApp interface.
   RATIONALE: Port 8081 avoids a clash with Jenkins on port 8080. The app
   runs as a systemd service so it auto-restarts on reboot without manual
   intervention.

Section 6 - JUnit Evidence                        : XXmXXs
   SUCCESS CHECKPOINT: /var/log/server.log shows unit test names with
   PASS/FAIL status (all 74 tests PASSED).
   RATIONALE: JUnit tests run automatically during the Gradle build to
   verify application correctness before deployment. H2 is used as the
   test database only; MariaDB is the persistent on-disk production
   database. This is permitted by the examiner.

Section 7 - CheckStyle Evidence                   : XXmXXs
   SUCCESS CHECKPOINT: /var/log/server.log shows CheckStyle rule violation
   names (e.g. NeedBracesCheck, AvoidStarImportCheck).
   RATIONALE: CheckStyle static analysis enforces coding standards as part
   of the build pipeline, catching style issues before deployment.

Section 8 - Exercise Database                     : XXmXXs
   SUCCESS CHECKPOINT: Examiner interacts with the application (e.g.
   create/retrieve a record) with no errors.
   RATIONALE: MariaDB provides persistent on-disk storage that survives VM
   reboots, with test data pre-loaded via data.sql using INSERT IGNORE INTO
   to prevent duplicate key errors on repeated deployments.


================================================================================
# How to Tell When Deployment Is Complete
================================================================================

The provisioning script outputs progress messages to the terminal. When
you see:

   ===== Project Server Deployment Complete: <date> =====

the system is ready. You can verify by:

   1. Opening a browser and navigating to https://<PROJECT_SERVER_IP>:8081
   2. Accept the self-signed certificate warning (click Advanced > Proceed)
   3. The LifestyleApp login/home page should load
   4. Navigate to the Exercises page and verify that pre-loaded exercises
      are displayed to confirm the database layer is operational


================================================================================
# Project - JUnit Evidence
================================================================================

Evidence that JUnit has run on the Project server can be found at
timestamp XXmXXs in the video. The JUnit test output (test names and
PASS/FAIL status) is shown on screen from /var/log/server.log at this
timestamp.

For reference, the grep command used in the video to display this is:

   sudo grep "Test:.*PASSED\|Test:.*FAILED" /var/log/server.log

Unit tests that run (74 tests, all PASSED):

   AdminControllerTest:
   - deleteUserSuccess                                       - PASSED
   - viewUserDetailsLoadsModel                               - PASSED
   - viewUserDetailsUserNotFound                             - PASSED
   - dashboardLoadsUserList                                  - PASSED

   AdminEditControllerTest:
   - passwordNotChangedWhenBlank                             - PASSED
   - passwordChangesWhenProvided                             - PASSED
   - editFormLoadsSuccessfully                               - PASSED

   ComBControllerTest:
   - testShowComBPage_savedFlag                              - PASSED
   - testSubmitComB_redirects                                - PASSED
   - testCombFormRedirect                                    - PASSED
   - testShowComBPage_existingDataLoaded                     - PASSED

   DashboardRestControllerTest:
   - getDashboardData_Authenticated_ReturnsData              - PASSED
   - getDashboardData_Unauthenticated_RedirectsToLogin       - PASSED
   - getDashboardData_WithCustomParams_PassesCorrectValues   - PASSED

   MetricLogControllerUnitTest:
   - showLogForm_AddsFormToModel_ReturnsCorrectView          - PASSED
   - submitLog_ValidationErrors_ReturnsFormView              - PASSED
   - submitLog_ValidForm_SavesDataAndRedirects               - PASSED

   MetricLogControllerWebTest:
   - submitLog_ValidationFailure_ReturnsFormView             - PASSED
   - showLogForm_WithGoal_AddsGoalToModel                    - PASSED
   - showLogForm_Unauthenticated_ReturnsUnauthorized         - PASSED
   - showLogForm_ReturnsCorrectViewAndModel                  - PASSED
   - postLogMetrics_ValidInput_RedirectsToLogMetrics         - PASSED
   - submitLog_MissingCsrf_ReturnsForbidden                  - PASSED

   PersonalControllerTest:
   - testShowPersonalForm_existingDataLoaded                 - PASSED
   - testSubmitPersonalForm_redirects                        - PASSED
   - testShowPersonalForm_savedFlag                          - PASSED

   ReminderControllerTest:
   - shouldShowReminderForm                                  - PASSED
   - shouldRedirectToSuccessWhenServiceSucceeds              - PASSED
   - shouldReturnViewWithErrorMessageWhenDuplicateFound      - PASSED

   UserControllerTest:
   - testEditPage                                            - PASSED
   - testDeleteRedirects                                     - PASSED
   - testAccountPage                                         - PASSED

   MetricLogIntegrationTest:
   - submitMetricLog_shouldSaveToDatabase                    - PASSED
   - submitMetricLog_WithDeleteFlag_ShouldRemoveFromDatabase - PASSED

   LifestyleAppApplicationTests:
   - contextLoads                                            - PASSED

   ComBFormTest:
   - testPrePersistSetsTimestamp                             - PASSED

   EntityTests:
   - personalDataTest                                        - PASSED
   - userCreationTest                                        - PASSED
   - userGoalTest                                            - PASSED
   - timestampTest                                           - PASSED

   PersonalDataTest:
   - testPrePersistSetsTimestamp                             - PASSED

   MetricLogRepositoryTest:
   - findAllByUser_ReturnsLogsForSpecificUser                - PASSED
   - findAllByUser_ReturnsEmpty_WhenNoLogsExistForUser       - PASSED
   - findAllByUser_DoesNotReturnLogsForOtherUsers            - PASSED

   UserRepositoryTest:
   - testFindByUserId                                        - PASSED
   - testFindByEmail                                         - PASSED

   AdminServiceImplTest:
   - getAllNonAdminUsers_returnsListFromRepository           - PASSED
   - getAllNonAdminUsers_returnsEmptyListWhenNoneFound       - PASSED

   ComBServiceImplTest:
   - testFindAllByUserId                                     - PASSED
   - testFindLatestByUserId                                  - PASSED
   - testSaveForCurrentUser                                  - PASSED
   - testGetLatestForCurrentUser                             - PASSED

   DashboardServiceTest:
   - getGraphDataForUser_MonthlyRange_CalculatesWeeklyAverages - PASSED
   - getGraphDataForUser_WeeklyRange_ReturnsRawData          - PASSED
   - getGraphDataForUser_NoLogs_ReturnsEmptyList             - PASSED
   - getGraphDataForUser_UserNotFound_ThrowsException        - PASSED

   LifestyleServiceTest:
   - shouldSaveCustomGoalWhenOptionIsOther                   - PASSED
   - shouldInsertNewGoalWhenNoneExists                       - PASSED
   - shouldUseFallbackTextWhenCustomGoalIsEmpty              - PASSED
   - testFindLifestyleByUserIdCallsRepository                - PASSED
   - shouldUpdateExistingGoalWhenOneExists                   - PASSED

   MetricServiceTest:
   - saveDailyLogs_IgnoresNullValues                         - PASSED
   - validateForm_RejectValueHigherThanMax                   - PASSED
   - validateForm_RejectValueLowerThanMin                    - PASSED
   - getMetricsForForm_MapsAllTypesToInputs                  - PASSED

   ReminderServiceTest:
   - shouldSaveRemindersWhenUserExistsAndNotDuplicate        - PASSED
   - shouldThrowExceptionWhenUserNotFound                    - PASSED
   - shouldThrowExceptionWhenUserAlreadySignedUp             - PASSED

   UserServiceTest:
   - createUserRepositoryTest                                - PASSED
   - deleteUserFailTest                                      - PASSED
   - userByIdReturnsUserTest                                  - PASSED
   - deleteUserSuccessTest                                   - PASSED

   MetricLogSystemTest:
   - submitLog_WithLogin_VerifiesSuccessMessage              - PASSED


================================================================================
# Project - CheckStyle Evidence
================================================================================

Evidence that CheckStyle has run on the Project server can be found at
timestamp XXmXXs in the video. The CheckStyle violation names are shown
on screen from /var/log/server.log at this timestamp.

For reference, the grep command used in the video to display this is:

   sudo grep "com.puppycrawl" /var/log/server.log

CheckStyle violations found:
   - NeedBracesCheck
   - MatchXpathCheck (singleLineCommentStartWithSpace)
   - VariableDeclarationUsageDistanceCheck
   - AvoidStarImportCheck
   - CustomImportOrderCheck
   - IndentationCheck
   - MissingJavadocMethodCheck
   - MissingJavadocTypeCheck
   - SummaryJavadocCheck
   - AbbreviationAsWordInNameCheck
   - MethodNameCheck
   - PackageNameCheck
   - LineLengthCheck
   - EmptyLineSeparatorCheck
   - FileTabCharacterCheck
   - OperatorWrapCheck
   - WhitespaceAfterCheck
   - WhitespaceAroundCheck


================================================================================
# Copy & Paste Reference
================================================================================

NOTE TO EXAMINER: The following items are provided for easy copy-paste
to eliminate potential typing errors. The examiner will not need to type
anything manually.

## Git Repository URL

   git@git.cardiff.ac.uk:c24053582/team_13_lifestyle_app.git

## Branch

   development

## Application URL

   https://<PROJECT_SERVER_IP>:8081

## How to Find the Project Server IP

   After terraform apply completes, the IP is shown in the Terraform
   output. You can retrieve it at any time by running:

      terraform output project_server_ip

   Or find it in the Azure DevTest Labs portal under the VM details.

## SSH Deploy Key (regenerated on each terraform apply)

   The deploy key is generated automatically during provisioning and
   cannot be hardcoded here because it regenerates on every terraform
   apply. To retrieve the public key after provisioning:

      sudo cat /home/adminuser/.ssh/id_ed25519.pub

   This value must be added as a Deploy Key in the GitLab repository:
   Settings > Repository > Deploy Keys > Add New

## JDK Location

   /opt/java/jdk-21.0.7+6

## JAVA_HOME

   /opt/java/jdk-21.0.7+6

## Application Log File (JUnit + CheckStyle Evidence)

   /var/log/server.log

## View JUnit Evidence

   sudo grep "Test:.*PASSED\|Test:.*FAILED" /var/log/server.log

## View CheckStyle Evidence

   sudo grep "com.puppycrawl" /var/log/server.log

## Firewall Ports Open

   8081 (LifestyleApp HTTPS)

## Database

   MariaDB - persistent on-disk database
   Database name: lifestyleapp
   Database user: root
   Database password: comsc


================================================================================
END OF PROJECT README
================================================================================