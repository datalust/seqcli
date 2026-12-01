# Builds the `datalust/seqcli` Docker images for linux/amd64 and linux/arm64, and, when
# DOCKER_TOKEN is set, pushes them along with a multi-arch manifest. Release versions (those without
# a prerelease suffix) are also tagged `{major}`, `{major}.{minor}` and `latest`.
#
# In CI (see publish-docker in .github/workflows/publish.yml) this runs against the commit that the
# triggering CI run built and tested, with CI_BUILD_NUMBER_BASE and CI_TARGET_BRANCH reproducing its version.
#
# Building the arm64 image on an x64 host requires binfmt to be configured (the workflow does this).

Push-Location $PSScriptRoot/../

. ./build/Build.Common.ps1

Write-Host "Run Number: $env:CI_BUILD_NUMBER_BASE"
Write-Host "Target Branch: $env:CI_TARGET_BRANCH"

$version = Get-SemVer

Write-Output "Building Docker images for version $version"

$framework = "net10.0"
$image = "datalust/seqcli"
$archs = @(
    @{ rid = "x64"; platform = "linux/amd64" },
    @{ rid = "arm64"; platform = "linux/arm64/v8" }
)

function Build-DockerImage($arch)
{
    $rid = "linux-$($arch.rid)"

    & dotnet publish src/SeqCli/SeqCli.csproj -c Release -f $framework -r $rid --self-contained /p:VersionPrefix=$version /p:PublishSingleFile=true
    if($LASTEXITCODE -ne 0) { exit 2 }

    & docker buildx build --platform "$($arch.platform)" -f dockerfiles/seqcli/$rid.Dockerfile -t "$($image):$version-$($arch.rid)" .
    if($LASTEXITCODE -ne 0) { exit 3 }
}

function Login-ToDocker()
{
    $ErrorActionPreference = "SilentlyContinue"

    Write-Output "$env:DOCKER_TOKEN" | docker login -u $env:DOCKER_USER --password-stdin
    if ($LASTEXITCODE) { exit 3 }

    $ErrorActionPreference = "Stop"
}

function Publish-DockerImage($arch)
{
    $ErrorActionPreference = "SilentlyContinue"

    & docker push "$($image):$version-$($arch.rid)"
    if($LASTEXITCODE -ne 0) { exit 3 }

    $ErrorActionPreference = "Stop"
}

function Get-DockerManifestTags()
{
    $tags = @($version)

    # Get-SemVer adds a prerelease suffix for every branch except `main`; only release versions
    # move the `{major}`, `{major}.{minor}` and `latest` tags.
    if (-not $version.Contains('-')) {
        $versionParts = $version.Split('.')
        $tags += "$($versionParts[0])", "$($versionParts[0]).$($versionParts[1])", "latest"
    }

    $tags
}

function Publish-DockerManifest($archs, $tags)
{
    $images = ""
    foreach ($arch in $archs) {
        $images += "$($image):$version-$($arch.rid) "
    }

    foreach ($tag in $tags) {
        Write-Output "Publishing manifest $($image):$tag"

        # We use `invoke-expression` here so each tag is treated as a separate arg; `--amend` replaces
        # the local copy of a moving tag (e.g. `latest`) left by an earlier run on the same machine.
        invoke-expression "docker manifest create --amend $($image):$tag $images"
        if ($LASTEXITCODE) { exit 4 }

        docker manifest push --purge "$($image):$tag"
        if ($LASTEXITCODE) { exit 4 }
    }
}

foreach ($arch in $archs) {
    Build-DockerImage($arch)
}

if ("$($env:DOCKER_TOKEN)" -ne "") {
    Login-ToDocker

    foreach ($arch in $archs) {
        Publish-DockerImage($arch)
    }

    Publish-DockerManifest $archs (Get-DockerManifestTags)
}

Pop-Location
