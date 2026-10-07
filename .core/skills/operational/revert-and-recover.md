# Skill: Revert and Recover

## Purpose

Undo a change cleanly without leaving the repository or deployment in a partial state. Covers source files, git submodule files, deployed DLLs, and deployed UI assets.

---

## Decision Tree

```
What needs to be reverted?
│
├── Source file in the main repository
│   └── git checkout -- <file>      (from repo root is fine)
│
├── Source file inside a git submodule
│   └── cd into the submodule directory FIRST
│       └── git checkout -- <file>
│       ⚠  Running git from the parent repo will NOT revert submodule content
│
├── Deployed backend DLL
│   ├── Option A: git checkout source → rebuild → redeploy
│   └── Option B: git stash / revert commit → rebuild → redeploy
│
└── Deployed UI files (.js / .json)
    └── git show HEAD:<relative-path> > <dest-path>
    └── Or: revert source file → re-copy artifact
```

---

## Reverting a Source File (Main Repository)

```powershell
Set-Location "C:\repos\<module>"

# Revert a single file
git checkout -- "Code/Service/ToolInstance/GetAllToolInstancesByName.cs"

# Verify: should now show no changes for that file
git status --short
```

Tip: `git diff -- <file>` to preview what will be discarded before reverting.

---

## Reverting a File in a Git Submodule

The submodule has its own `.git` context. Running `git checkout` from the parent repo **will silently do nothing** for submodule-owned files.

```powershell
# 1. Navigate INTO the submodule
Set-Location "C:\repos\<module>\Code\<SubmoduleName>"

# 2. Revert the file
git checkout -- "Code/Service/<Area>/<File>.cs"

# 3. Verify from inside the submodule
git status --short
# Expected: empty (file no longer listed as modified)

# 4. Verify from the parent repo — the submodule entry should clear
Set-Location "C:\repos\<module>"
git status --short
# Expected: submodule no longer listed as "modified content"
```

---

## Reverting a Deployed DLL

A deployed DLL is not tracked in the deployment folder. To restore the previous version:

**Option A — restore previous source and rebuild**
```powershell
Set-Location "C:\repos\<module>"

# If change is staged/unstaged
git checkout -- "Code/Service/<Area>/<File>.cs"

# If in a commit — identify commit and reset
git log --oneline -5
git revert <commit-hash>   # or: git reset --soft HEAD~1

# Rebuild
dotnet build "<Solution>.sln" -t:Rebuild --nologo -v quiet

# Redeploy (see deploy-and-verify.md)
```

---

## Post-Revert Verification

After reverting source files, redeploy and confirm the service is running correctly:

```powershell
# 1. Confirm source is clean
git status --short          # should be empty
git diff HEAD -- <file>     # should be empty

# 2. Rebuild
dotnet build "<Solution>.sln" --nologo

# 3. Redeploy following deploy-and-verify.md

# 4. Smoke test
Invoke-RestMethod "http://localhost:5010/api/<Label>/Execute" `
    -Method POST -ContentType "application/json" -Body '{"input":{}}'
```

---

## Common Mistakes

| Mistake | Result | Correct Approach |
|---|---|---|
| `git checkout` from parent repo on submodule file | Silently does nothing | `cd` into submodule first |
| Reverting source but not redeploying | Old binary still active | Follow deploy-and-verify.md |
| Copying DLL while backend is running | Stale DLL retained (silent failure) | Stop backend before copy |
| Reverting wrong file path (typo) | No change applied | Run `git status` to confirm revert took effect |
