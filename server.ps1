$port = 8080
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$port/")
$listener.Start()
Write-Host "Listening on port $port..."

while ($listener.IsListening) {
    $context = $listener.GetContext()
    $request = $context.Request
    $response = $context.Response

    $path = $request.Url.LocalPath
    if ($path -eq "/") { $path = "/index.html" }
    
    # Simple path traversal prevention
    $path = $path -replace "\.\.", ""
    $path = $path.TrimStart('/')
    
    $localPath = Join-Path -Path $PWD -ChildPath $path
    
    if (Test-Path $localPath -PathType Leaf) {
        try {
            $content = [System.IO.File]::ReadAllBytes($localPath)
            
            $extension = [System.IO.Path]::GetExtension($localPath).ToLower()
            $contentType = "application/octet-stream"
            switch ($extension) {
                ".html" { $contentType = "text/html" }
                ".css"  { $contentType = "text/css" }
                ".js"   { $contentType = "application/javascript" }
                ".png"  { $contentType = "image/png" }
                ".jpg"  { $contentType = "image/jpeg" }
                ".gif"  { $contentType = "image/gif" }
            }
            
            $response.ContentType = $contentType
            $response.ContentLength64 = $content.Length
            $response.OutputStream.Write($content, 0, $content.Length)
        } catch {
            $response.StatusCode = 500
        }
    } else {
        $response.StatusCode = 404
    }
    
    $response.Close()
}
