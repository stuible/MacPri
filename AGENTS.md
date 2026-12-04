# Agent notes

- MacPri is a one-way downstream fork of [MakePri](https://github.com/trungnt2910/MakePri).
  Don't open pull requests upstream or merge upstream changes in.
- macOS on Apple Silicon is the only supported platform. Don't add code paths or build options
  for Linux or Windows.
- The output must stay byte-identical to the Windows SDK's `MakePri.exe`. Run
  `ctest --test-dir build --output-on-failure` before committing.
- Commit straight to `main` with Conventional Commits.
