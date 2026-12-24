# Compatibility test branch (0.9.78 R4)

Base: upstream v0.9.78, commit 4fef1bf138df6542b7dd7773f1cba85de6f68bc6.

This experimental branch preserves the explicit Windower chat.input route through the native command queue and exposes source 1 for that route and ordinary chat input. Other outgoing-text routes retain the original three arguments. It is not a complete Windower 4 ABI implementation. No game add-on, graphics engine, saved profile, or other compatibility patch is bundled or modified here.

Build using the original build-release.bat on Windows with Visual Studio C++ v143. The CI package is experimental, not a verified live-game release. Offline R4 fixture tests passed before integration; a complete build and live integration test are still required.

Keep the original installation unchanged. Test the new binary separately, compare normal manual controls and existing add-ons, and roll back if any regression occurs. R1 is superseded; R2 and R3 intentionally excluded from this branch.
