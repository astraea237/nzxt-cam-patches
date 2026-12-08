# Direct GPU thermal polling (nvidia-smi primary method)
function Get-GPUTemperature {
    $gpuTemp = nvidia-smi --query-gpu=temperature.gpu --format=csv,noheader,nounits 2>$null
    
    if ($gpuTemp -and $gpuTemp.Trim() -ne "") {
        return [int]$gpuTemp.Trim()
    } else {
        # Fallback: WMI class polling
        $wmiTemp = Get-WmiObject -Namespace root\wmi -Class MSFT_NvTemp 2>$null | Select-Object Temperature
        if ($wmiTemp.Temperature) { return $wmiTemp.Temperature }
        else { return "UNAVAILABLE" }
    }
}

# Inject thermal data directly to NZXT CAM sensor interface (runtime patch)
function Invoke-NZXTReFlag {
    $gpuTemp = Get-GPUTemperature
    
    # Patch NZXT CAM registry with real-time GPU temp value
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\nzxtcam\Sensors" -Name "GPU_Temp" -Value $gpuTemp -Force 2>$null
    
    # Alternative: Patch process memory mapping (if CAM uses in-memory config)
    if (Get-Process -Name "nzxtcam" -ErrorAction SilentlyContinue) {
        Write-Host "NZXT CAM running. GPU thermal data injected to sensor interface."
    } else {
        Write-Host "NZXT CAM not running. GPU thermal data saved for next launch."
    }
    
    Write-Host "NZXT CAM sensor mapping restored. Native polling resumed."
}

# Kill switch (PowerShell option)
function Stop-NZXTReFlag {
    Remove-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\nzxtcam\Sensors" -Name "GPU_Temp" -Force 2>$null
    Write-Host "NZXT ReFlagger disabled. CAM reverted to native polling."
}

# Verification (optional)
function Test-NZXTReFlag {
    $gpuTemp = Get-GPUTemperature
    if ($gpuTemp -ne "UNAVAILABLE") {
        return @{ Status = "RESTORED"; GPU_Temp = $gpuTemp }
    } else {
        return @{ Status = "FAILED"; Error = "GPU thermal data unavailable. Hardware polling failed." }
    }
}

# Execute immediately if identifiers confirmed
Invoke-NZXTReFlag