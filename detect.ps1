$shortcutxml = @"
<?xml version="1.0" encoding="utf-8"?>
<shortcuts>
    <shortcut>
        <name>App Store</name>
        <iconfile>Icon\widgets.ico</iconfile>
        <iconlocalpath>C:\Program Files\Common Files\Group\Icons</iconlocalpath>
        <url>companyportal:</url>
        <urlargs></urlargs>
        <installpaths>
            <path>C:\Users\Public\Desktop</path>
            <path>C:\ProgramData\Microsoft\Windows\Start Menu</path>
        </installpaths>
    </shortcut>
</shortcuts>
"@

$shellapp = New-Object -ComObject Shell.Application

[xml]$scxml = $shortcutxml
$shortcuts = $scxml.SelectNodes("//shortcut")

$detected = 1

foreach($shortcut in $shortcuts) {

    #check path
    foreach($path in $shortcut.installpaths.path) {

        $linkname =  $shortcut.name + ".lnk"
        $FullPath = Join-Path -Path $path -ChildPath $linkname

        if((Test-Path $FullPath)) {
            
            #check shortcut target
            $lnkfile = Get-Item -path $FullPath
            $folder = $shellapp.Namespace($lnkfile.Directory.FullName)
            $file = $folder.ParseName($lnkfile.Name)
            $target = $folder.GetDetailsOf($file, 203) 

           if( -not($shortcut.url -eq  $target)) {
                $detected = 0
           }          
        } else {
            $detected = 0
        }
    }
}

if($detected) {
    write-host "True"
}
