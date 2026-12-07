# Contributing to 1xops

Thank you for helping. This page is the one contribution guide for the whole repository, including every plugin in
`plugins/`.

## Start with an issue

- A bug or an idea: [open an issue](https://github.com/nnthanh101/1xops/issues). Say what you did, what you expected and
  what happened.
- A security problem: do not open a public issue. Contact the maintainer privately (address in [NOTICE](NOTICE)).
- A new catalogue plugin, vendor or dependency: propose it in an issue first. The maintainer selects the catalogue, and
  anything third-party needs the maintainer's approval and a line in [NOTICE](NOTICE).

## Make a change

1. Set up your clone: [docs/setup.md](docs/setup.md), section "Contribute".
2. Work on a `feature/<name>` branch cut from `develop`. One capability per pull request.
3. Run `task gate` before you open the pull request. It runs what the release check runs: lint, tests, the workflow,
   the image and the terminal proof.
4. Write commits as [Conventional Commits](https://www.conventionalcommits.org/) (`feat:`, `fix:`, `chore:`) and end
   the subject with `Refs #N`, the issue number.
5. Open the pull request against `develop`. Say how you proved the change on what a customer receives.

## What to leave as it is

| Folder | Rule |
|---|---|
| `upstream/` | Pinned vendor repositories. A change belongs in the vendor's own repository; here only the pin moves |
| `plugins/1ops/library/` | AWS's files, copied unchanged. Send a fix to [aws/tools-for-devops-agent](https://github.com/aws/tools-for-devops-agent); `plugins/1ops/UPSTREAM.md` explains how an update is taken |
| `plugins/<link>` | A catalogue link. The maintainer adds or removes these |
| The marketplace list (`marketplace.json`) | What ships. The maintainer changes it after review |

## Keep it safe

- No key, token, password, account number or customer name in a commit, an issue or a pull request.
- Settings go in `.env.1xops` as non-secret `KEY=value` lines.
- Cloud access in examples and proofs is read-only.

## Licence of your contribution

1xops is licensed under Apache-2.0 ([LICENSE](LICENSE)). By submitting a contribution you agree that it is licensed
under the same terms (Apache-2.0, section 5), and that you have the right to submit it.

## Conduct

Everyone taking part follows the [Code of Conduct](CODE_OF_CONDUCT.md).

---
Copyright 2026 Nhat-Thanh Nguyen (nnthanh101@gmail.com), OceanSoft.io. Apache-2.0.
