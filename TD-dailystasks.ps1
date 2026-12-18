# TD-dailystasks.ps1
# COMP-312 Server Installation and Configuration 
# Final Project
# by Devo-the-Developer

# Objective: Write a powershell script that works in accordance with the course project requirements. 

Write-Progress -Activity "Setting up the environment..." -Status "0% Complete" -PercentComplete 0

$ErrorActionPreference = 'Stop'                                                     # Any command with a non-terminating error will now terminate

Write-Progress -Activity "Setting up the environment..." -Status "5% Complete" -PercentComplete 5

$LastN = 10                                                                         # Limit 10 entries for the newest logs
$CI = Get-ComputerInfo                                                              # Computer information object so that other variables can use it instead of calling it directly
$EID_CREATED_USER = 4720                                                            # IDs for various Event Log items
$EID_LOCKED_OUT_USER = 4740
#$EID_DISABLED_USER = 4725

Write-Progress -Activity "Gathering relevant information..." -Status "26% Complete" -PercentComplete 26

try {

    # INFORMATION GATHERING

    $Timestamp = Get-Date                                                               # Timestamp
    $Hostname = $CI.CsName                                                              # System Hostname
    $Uptime = ($Timestamp) - (Get-CimInstance Win32_OperatingSystem).LastBootUpTime     # Uptime
    $DCStatus = (Get-Service -Name NTDS).Status                                         # DC status
    $DNSStatus = (Get-Service -Name DNS).Status                                         # DNS service status
    $BytesAvailable = (Get-Volume C).SizeRemaining                                      # Number of bytes available on disk 
    $DiskSpace = Get-Disk -Number 1                                                     # Currently gets the right disk object but does not get available space
    $TotalMemory = $CI.OsTotalVirtualMemorySize                                         # The total amount of memory on the system
    $FreeMemory  = $CI.OsFreeVirtualMemory                                              # The amount of memory that is not in use by the system
    $InUseMemory = $CI.OsInUseVirtualMemory                                             # The amount of memory that is in use by the system 
    $DisabledUsers = Get-AdUser -Filter 'Enabled -eq "False"'                           # Disabled users

    Write-Progress -Activity "Going through system errors..." -Status "84% Complete" -PercentComplete 84

    # The following try-catch blocks are necessary because the command will throw a non-terminating exception when running. 
    # By using these blocks, I can instead set a static message within those variables instead of whatever the error is. 

    try {
        $SystemErrors = Get-EventLog -LogName System -EntryType Error -Newest $LastN | Select-Object Message, EventId, TimeGenerated                 
    } catch [System.ArgumentException] {
        $SystemErrors = "No system errors were found."
    }

    Write-Progress -Activity "Viewing account histories..." -Status "89% Complete" -PercentComplete 89

    try {
        $NewlyCreatedUsers = Get-EventLog -LogName Security -Newest $LastN -InstanceID $EID_CREATED_USER
    } catch [System.ArgumentException] {
        $NewlyCreatedUsers = "No newly created users were found."
    }

    Write-Progress -Activity "Finding users who are locked out..." -Status "95% Complete" -PercentComplete 95

    try {
        $LockedOutAccounts = Get-EventLog -LogName Security -Newest $LastN -InstanceID $EID_LOCKED_OUT_USER
    } catch [System.ArgumentException] {
        $LockedOutAccounts = "No recently locked out accounts were found."
    }

    Write-Progress -Activity "Done!" -Status "100% Complete" -PercentComplete 100

    # WRITING OUTPUT 

    Write-Output "======= DAILY TASK RESULTS ======="

    Write-Output $Timestamp

    Write-Output "Hostname: $($Hostname)"

    Write-Output "Server Uptime: $($Uptime.Hours) hours, $($Uptime.Minutes) minutes, and $($Uptime.Seconds) seconds"

    Write-Output "Domain Status: $($DCStatus)"

    Write-Output "DNS Status: $($DNSStatus)"

    Write-Output "Available Disk Space on C: (Bytes): $($BytesAvailable)"

    Write-Output "Memory: $($TotalMemory) Bytes Total, $($FreeMemory) Bytes Free, $($InUseMemory) Bytes In Use"

    Write-Output "Recent System Errors (if any, listed as ID, Time Generated):" 

    $SystemErrors | ForEach-Object -Process {"$($_.EventID), $($_.TimeGenerated)"}

    Write-Output "Recently Created Users (if any):" $NewlyCreatedUsers

    $NewlyCreatedUsers | ForEach-Object -Process {$_.Name}

    Write-Output "Locked Out Accounts (if any):"

    $LockedOutAccounts | ForEach-Object -Process {$_.Name}

    Write-Output "Recently Disabled Accounts (if any):"

    $DisabledUsers | ForEach-Object -Process {$_.Name}

    Write-Output "======= END DAILY TASK RESULTS ======"

} catch [Exception] {
    Write-Output "An unexpected error ocurred. Error: $($_.Exception.Message)"
}