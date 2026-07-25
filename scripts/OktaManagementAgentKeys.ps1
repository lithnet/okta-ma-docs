Set-StrictMode -Version Latest

function ConvertTo-OktaBase64Url {
    [OutputType([string])]
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [byte[]]
        $Value
    )

    if ($Value.Length -eq 0) {
        throw 'The value to encode cannot be empty.'
    }

    return [Convert]::ToBase64String($Value).TrimEnd('=').Replace('+', '-').Replace('/', '_')
}

function ConvertTo-OktaNormalizedCertificateThumbprint {
    [OutputType([string])]
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]
        $Thumbprint
    )

    $normalized = ($Thumbprint -replace '\s', '').ToUpperInvariant()

    if ($normalized -notmatch '^[0-9A-F]{40}$') {
        throw 'The certificate thumbprint must contain exactly 40 hexadecimal characters.'
    }

    return $normalized
}

function Resolve-OktaOutputPath {
    [OutputType([string])]
    [CmdletBinding()]
    param(
        [string]
        $OutputPath,

        [switch]
        $Force
    )

    if ([string]::IsNullOrWhiteSpace($OutputPath)) {
        return $null
    }

    $resolvedPath = [IO.Path]::GetFullPath($OutputPath)
    $parentPath = [IO.Path]::GetDirectoryName($resolvedPath)

    if ([string]::IsNullOrWhiteSpace($parentPath) -or -not [IO.Directory]::Exists($parentPath)) {
        throw "The output directory '$parentPath' does not exist."
    }

    if ([IO.File]::Exists($resolvedPath) -and -not $Force) {
        throw "The output file '$resolvedPath' already exists. Specify -Force to replace it."
    }

    return $resolvedPath
}

function Get-OktaManagementAgentCertificate {
    [OutputType([System.Security.Cryptography.X509Certificates.X509Certificate2])]
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]
        $Thumbprint
    )

    $normalizedThumbprint = ConvertTo-OktaNormalizedCertificateThumbprint -Thumbprint $Thumbprint
    $storeLocations = @('CurrentUser', 'LocalMachine')

    foreach ($storeLocation in $storeLocations) {
        $certificatePath = "Cert:\$storeLocation\My\$normalizedThumbprint"

        if (Test-Path -LiteralPath $certificatePath) {
            return Get-Item -LiteralPath $certificatePath
        }
    }

    throw "A certificate with thumbprint '$normalizedThumbprint' was not found in CurrentUser\My or LocalMachine\My."
}

function Assert-OktaManagementAgentCertificate {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [System.Security.Cryptography.X509Certificates.X509Certificate2]
        $Certificate
    )

    $now = Get-Date

    if ($now -lt $Certificate.NotBefore) {
        throw "Certificate '$($Certificate.Thumbprint)' is not valid until $($Certificate.NotBefore.ToUniversalTime().ToString('O'))."
    }

    if ($now -gt $Certificate.NotAfter) {
        throw "Certificate '$($Certificate.Thumbprint)' expired at $($Certificate.NotAfter.ToUniversalTime().ToString('O'))."
    }

    if (-not $Certificate.HasPrivateKey) {
        throw "Certificate '$($Certificate.Thumbprint)' does not have an associated private key."
    }

    foreach ($extension in $Certificate.Extensions) {
        if ($extension.Oid.Value -eq '2.5.29.15') {
            $keyUsage = [System.Security.Cryptography.X509Certificates.X509KeyUsageExtension]$extension
            $digitalSignature = [System.Security.Cryptography.X509Certificates.X509KeyUsageFlags]::DigitalSignature

            if (($keyUsage.KeyUsages -band $digitalSignature) -eq 0) {
                throw "Certificate '$($Certificate.Thumbprint)' does not permit digital signatures."
            }
        }
    }
}

function New-OktaPublicJwkObject {
    [OutputType([System.Collections.Specialized.OrderedDictionary])]
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [System.Security.Cryptography.X509Certificates.X509Certificate2]
        $Certificate
    )

    Assert-OktaManagementAgentCertificate -Certificate $Certificate
    $keyId = ConvertTo-OktaNormalizedCertificateThumbprint -Thumbprint $Certificate.Thumbprint
    $rsa = [System.Security.Cryptography.X509Certificates.RSACertificateExtensions]::GetRSAPublicKey($Certificate)

    if ($null -ne $rsa) {
        try {
            if ($rsa.KeySize -lt 2048) {
                throw "Certificate '$keyId' has a $($rsa.KeySize)-bit RSA key. The Okta management agent requires at least 2048 bits."
            }

            $parameters = $rsa.ExportParameters($false)

            return [ordered]@{
                kty = 'RSA'
                use = 'sig'
                kid = $keyId
                alg = 'RS256'
                n = ConvertTo-OktaBase64Url -Value $parameters.Modulus
                e = ConvertTo-OktaBase64Url -Value $parameters.Exponent
            }
        }
        finally {
            $rsa.Dispose()
        }
    }

    $ecdsa = [System.Security.Cryptography.X509Certificates.ECDsaCertificateExtensions]::GetECDsaPublicKey($Certificate)

    if ($null -eq $ecdsa) {
        throw "Certificate '$keyId' does not contain a supported RSA or EC public key."
    }

    try {
        $parameters = $ecdsa.ExportParameters($false)
        $curveOid = $parameters.Curve.Oid.Value

        if ([string]::IsNullOrWhiteSpace($curveOid)) {
            $curveOid = $parameters.Curve.Oid.FriendlyName
        }

        switch ($curveOid) {
            '1.2.840.10045.3.1.7' {
                $curveName = 'P-256'
                $algorithm = 'ES256'
            }
            'nistP256' {
                $curveName = 'P-256'
                $algorithm = 'ES256'
            }
            '1.3.132.0.34' {
                $curveName = 'P-384'
                $algorithm = 'ES384'
            }
            'nistP384' {
                $curveName = 'P-384'
                $algorithm = 'ES384'
            }
            '1.3.132.0.35' {
                $curveName = 'P-521'
                $algorithm = 'ES512'
            }
            'nistP521' {
                $curveName = 'P-521'
                $algorithm = 'ES512'
            }
            default {
                throw "Certificate '$keyId' uses unsupported EC curve '$curveOid'. Supported curves are P-256, P-384, and P-521."
            }
        }

        return [ordered]@{
            kty = 'EC'
            use = 'sig'
            kid = $keyId
            alg = $algorithm
            crv = $curveName
            x = ConvertTo-OktaBase64Url -Value $parameters.Q.X
            y = ConvertTo-OktaBase64Url -Value $parameters.Q.Y
        }
    }
    finally {
        $ecdsa.Dispose()
    }
}

function Export-OktaPublicKeyDocument {
    [OutputType([string])]
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [System.Security.Cryptography.X509Certificates.X509Certificate2]
        $Certificate,

        [string]
        $ResolvedOutputPath,

        [switch]
        $AsKeySet
    )

    $publicJwk = New-OktaPublicJwkObject -Certificate $Certificate
    $document = if ($AsKeySet) { [ordered]@{ keys = @($publicJwk) } } else { $publicJwk }
    $json = $document | ConvertTo-Json -Depth 5

    if (-not [string]::IsNullOrWhiteSpace($ResolvedOutputPath)) {
        $utf8WithoutBom = New-Object System.Text.UTF8Encoding($false)
        [IO.File]::WriteAllText($ResolvedOutputPath, $json, $utf8WithoutBom)
    }

    return $json
}

function ConvertTo-OktaPublicJwk {
    [OutputType([string])]
    [CmdletBinding(DefaultParameterSetName = 'Thumbprint')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Thumbprint')]
        [string]
        $Thumbprint,

        [Parameter(Mandatory = $true, ValueFromPipeline = $true, ParameterSetName = 'Certificate')]
        [System.Security.Cryptography.X509Certificates.X509Certificate2]
        $Certificate,

        [string]
        $OutputPath,

        [switch]
        $Force
    )

    process {
        $resolvedOutputPath = Resolve-OktaOutputPath -OutputPath $OutputPath -Force:$Force

        if ($PSCmdlet.ParameterSetName -eq 'Thumbprint') {
            $Certificate = Get-OktaManagementAgentCertificate -Thumbprint $Thumbprint
        }

        return Export-OktaPublicKeyDocument -Certificate $Certificate -ResolvedOutputPath $resolvedOutputPath
    }
}

function ConvertTo-OktaPublicJwks {
    [OutputType([string])]
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseSingularNouns', '', Justification = 'JWKS is the standards-defined name for a JSON Web Key Set.')]
    [CmdletBinding(DefaultParameterSetName = 'Thumbprint')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Thumbprint')]
        [string]
        $Thumbprint,

        [Parameter(Mandatory = $true, ValueFromPipeline = $true, ParameterSetName = 'Certificate')]
        [System.Security.Cryptography.X509Certificates.X509Certificate2]
        $Certificate,

        [string]
        $OutputPath,

        [switch]
        $Force
    )

    process {
        $resolvedOutputPath = Resolve-OktaOutputPath -OutputPath $OutputPath -Force:$Force

        if ($PSCmdlet.ParameterSetName -eq 'Thumbprint') {
            $Certificate = Get-OktaManagementAgentCertificate -Thumbprint $Thumbprint
        }

        return Export-OktaPublicKeyDocument -Certificate $Certificate -ResolvedOutputPath $resolvedOutputPath -AsKeySet
    }
}

function New-OktaManagementAgentCertificate {
    [OutputType([pscustomobject])]
    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Medium')]
    param(
        [string]
        $Subject = 'CN=Lithnet Okta Management Agent',

        [ValidateSet('RSA', 'P-256', 'P-384', 'P-521')]
        [string]
        $KeyType = 'RSA',

        [ValidateRange(2048, 16384)]
        [int]
        $RsaKeyLength = 3072,

        [ValidateSet('CurrentUser', 'LocalMachine')]
        [string]
        $StoreLocation = 'CurrentUser',

        [string]
        $Provider = 'Microsoft Software Key Storage Provider',

        [datetime]
        $NotAfter = (Get-Date).AddYears(2),

        [string]
        $OutputPath,

        [switch]
        $Force
    )

    $resolvedOutputPath = Resolve-OktaOutputPath -OutputPath $OutputPath -Force:$Force

    if ($NotAfter -le (Get-Date)) {
        throw 'The certificate expiry date must be in the future.'
    }

    $target = "Cert:\$StoreLocation\My"
    $action = "Create a non-exportable $KeyType signing certificate"

    if ($null -ne $resolvedOutputPath) {
        $action = "$action and write its public JWK to '$resolvedOutputPath'"
    }

    if (-not $PSCmdlet.ShouldProcess($target, $action)) {
        return
    }

    $certificateParameters = @{
        Type = 'Custom'
        Subject = $Subject
        FriendlyName = 'Lithnet Okta Management Agent OAuth signing'
        KeyUsage = 'DigitalSignature'
        KeyExportPolicy = 'NonExportable'
        Provider = $Provider
        CertStoreLocation = "Cert:\$StoreLocation\My"
        NotAfter = $NotAfter
    }

    switch ($KeyType) {
        'RSA' {
            $certificateParameters.KeyAlgorithm = 'RSA'
            $certificateParameters.KeyLength = $RsaKeyLength
            $certificateParameters.HashAlgorithm = 'SHA256'
        }
        'P-256' {
            $certificateParameters.KeyAlgorithm = 'ECDSA_nistP256'
            $certificateParameters.CurveExport = 'CurveName'
            $certificateParameters.HashAlgorithm = 'SHA256'
        }
        'P-384' {
            $certificateParameters.KeyAlgorithm = 'ECDSA_nistP384'
            $certificateParameters.CurveExport = 'CurveName'
            $certificateParameters.HashAlgorithm = 'SHA384'
        }
        'P-521' {
            $certificateParameters.KeyAlgorithm = 'ECDSA_nistP521'
            $certificateParameters.CurveExport = 'CurveName'
            $certificateParameters.HashAlgorithm = 'SHA512'
        }
    }

    $certificate = $null

    try {
        $certificate = New-SelfSignedCertificate @certificateParameters -ErrorAction Stop
    }
    catch {
        throw "Failed to create the certificate in $StoreLocation\My. $($_.Exception.Message)"
    }

    if ($null -eq $certificate) {
        throw "Failed to create the certificate in $StoreLocation\My. The certificate provider did not return a certificate."
    }

    $jwk = Export-OktaPublicKeyDocument -Certificate $certificate -ResolvedOutputPath $resolvedOutputPath

    return [pscustomobject]@{
        Certificate = $certificate
        Thumbprint = ConvertTo-OktaNormalizedCertificateThumbprint -Thumbprint $certificate.Thumbprint
        StoreLocation = "$StoreLocation\My"
        Jwk = $jwk
        JwkPath = $resolvedOutputPath
    }
}
