# Anland Android 10 backport

The Android 10 work lives in:
`ayumi36/anland-termux@android10-api29`

The branch lowers the Android floor to API 29 while adding compatibility
fallbacks and validation rather than changing only minSdk.

The successful build is locked by branch SHA and artifact hash in this pack.

The APK still depends on matching Termux/shared-UID expectations and the
device-specific Android graphics path, so build verification should not be
confused with universal device compatibility.
