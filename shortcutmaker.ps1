param (
    [Parameter(Mandatory=$true)]
    [ValidateScript({Test-Path $_ -PathType 'Leaf'})] 
    [string]$argsXML, 
    [Parameter(Mandatory=$true)]
    [ValidateSet("Install", "Uninstall")]
    [string]$Action
)


[xml]$scxml = gc $argsXML

$Shell = New-Object -ComObject WScript.Shell

$shortcuts = $scxml.SelectNodes("//shortcut")
foreach($shortcut in $shortcuts) {
    #check the shortcut info is all present

    if($shortcut.name -eq $null) { 
        write-host "No shortcut name provided in xml"
        exit 1
     }

     if($shortcut.url -eq $null) { 
        write-host "No shortcut url provided in xml"
        exit 1
     }

     if($shortcut.iconfile -ne $null) {
        if($shortcut.iconlocalpath -eq $null) {
            write-host "iconfile requires iconlocalpath"
            exit 1
        } else {
            #$rpath = Resolve-Path($shortcut.iconfile)
           if(-not(test-path($shortcut.iconfile))) {
                write-host "iconfile does not exists"
               exit 1
           }
       
        }
     }

    
     if($Action -eq "Install") {

        foreach($path in $shortcut.installpaths.path) {

            if(-not(test-path($path))) {
                New-Item -ItemType 'Directory' -Path $path
            }

            $linkname =  $shortcut.name + ".lnk"
            $FullPath = Join-Path -Path $path -ChildPath $linkname
            $objsc=$null
            $objsc = $Shell.CreateShortcut($FullPath)

            $objsc.TargetPath = $shortcut.url


            if($shortcut.iconfile -ne $null) {

                if(!(test-path($shortcut.iconlocalpath))) { 
                    New-Item -ItemType Directory -Force -Path $shortcut.iconlocalpath         
                }

                Copy-Item $shortcut.iconfile $shortcut.iconlocalpath -ErrorAction Stop
                $icfile = $shortcut.iconfile -replace '.+\\([^\\]+)$', '$1'

                $objsc.IconLocation = $shortcut.iconlocalpath + "\" + $icfile

            }
             
            if($shortcut.urlargs -ne $null) {
                $objsc.Arguments = $shortcut.urlargs
            } 

            $objsc.Save()  
        }


     } else {
        foreach($path in $shortcut.installpaths.path) {
            $linkname =  $shortcut.name + ".lnk"
            $FullPath = Join-Path -Path $path -ChildPath $linkname
            Remove-Item -Path  $FullPath
        }

        $icfile = $shortcut.iconfile -replace '.+\\([^\\]+)$', '$1'
        $rmfile = $shortcut.iconlocalpath + "\" + $icfile
        if(test-path("$rmfile")) {
            Remove-Item -Path $rmfile
        }
    

     }



}