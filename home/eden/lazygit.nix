{ lib, config, ... }:

{
  programs.lazygit = {
    enable = config.pixel.profiles.workstation.enable && config.programs.git.enable;

    # https://github.com/jesseduffield/lazygit/blob/master/docs/Config.md#default
    settings = {
      gui = {
        scrollHeight = 10;
        scrollPastBottom = false;
        skipRewordInEditorWarning = true;
        sidePanelWidth = 0.22;
        expandFocusedSidePanel = true;
        separateStagedAndUnstagedFiles = false;
        enlargedSideViewLocation = "top";
        fileTreeSortOrder = "foldersFirst";

        theme = {
          activeBorderColor = [
            "#a6da95"
            "#b7bdf8"
            "bold"
          ];
          inactiveBorderColor = [
            "#a5adcb"
            "#5b6078"
          ];
          optionsTextColor = [ "#8aadf4" ];
          selectedLineBgColor = [ "#363a4f" ];
          cherryPickedCommitBgColor = [ "#494d64" ];
          cherryPickedCommitFgColor = [ "#b7bdf8" ];
          unstagedChangesColor = [ "#ed8796" ];
          defaultFgColor = [ "#cad3f5" ];
          searchingActiveBorderColor = [ "#eed49f" ];

          authorColors.Eden = "#8bd5ca";
          branchColorPatterns = {
            "^release(/|$)" = "#eed49f";
            "^hotfix(/|$)" = "#ed8796";
            "^feature(/|$)" = "#a6da95";
          };
        };

        showNumstatInFilesView = true;
        # showRandomTip = false;
        showCommandLog = false;
        showBottomLine = false;
        showPanelJumps = false;
        nerdFontsVersion = "3";
        showDivergenceFromBaseBranch = "arrowAndNumber";
        commandLogSize = 5;
        filterMode = "fuzzy";
        statusPanelView = "allBranchesLog";
      };

      git = {
        diffRenderers = lib.lists.singleton {
          colorArg = "always";
          command = lib.strings.escapeShellArgs [
            "delta"
            "--paging=never"
            "--dark"
            "--hyperlinks"
            "--hyperlinks-file-link-format=lazygit-edit://{path}:{line}"
          ];
        };

        branchLogs = [
          {
            customLogCommand = "git log --graph --color=always --abbrev-commit --decorate --format=format:'%C(bold blue)%h%C(reset) - %C(bold green)(%ar)%C(reset) %C(white)%s%C(reset) %C(dim white)- %an%C(reset)%C(auto)%d%C(reset)' {{branchName}} --";
          }
          { }
        ];

        allBranchesLogs = [
          {
            customLogCommand = "git log --graph --all --color=always --abbrev-commit  --decorate --format=format:'%C(bold blue)%h%C(reset) - %C(bold cyan)%aD%C(reset) %C(bold green)(%ar)%C(reset)%C(auto)%d%C(reset)%n''          %C(white)%s%C(reset) %C(dim white)- %an%C(reset)'";
          }
          { }
        ];

        autoFetch = false;
        overrideGpg = true;
        parseEmoji = true;
      };

      update = {
        method = "never";
      };

      os = {
        # edit = "[ -z \"$NVIM\" ] && (nvim -- {{filename}}) || (nvim --server \"$NVIM\" --remote-send \"q\" && nvim --server \"$NVIM\" --remote {{filename}})";
        editPreset = "nvim-remote";
      };

      notARepository = "skip";
      disableStartupPopups = true;
      promptToReturnFromSubprocess = false;

      customCommands = [
        {
          key = "<c-n>";
          description = "New branch with prefix";
          context = "localBranches";
          loadingText = "Creating branch";
          prompts = [
            {
              type = "menu";
              title = "Creating new branch. What kind of branch is it?";
              options = [
                {
                  name = "feature";
                  value = "feat";
                }
                {
                  name = "hotfix";
                  value = "hotfix";
                }
                {
                  name = "fix/bugfix";
                  value = "fix";
                }
                {
                  name = "chore";
                  value = "chore";
                }
                {
                  name = "experiment";
                  value = "experiment";
                }
              ];
            }
            {
              type = "input";
              title = "What is the new branch name?";
              initialValue = "";
            }
          ];
          command = "git checkout -b {{index .PromptResponses 0}}/{{index .PromptResponses 1}}";
        }
        {
          key = "<c-r>";
          description = "Create pull request on GitHub";
          context = "files, localBranches";
          loadingText = "Creating pull request on GitHub";
          prompts = [
            {
              type = "input";
              title = "Pull Request Title";
              key = "title";
            }
            {
              type = "input";
              title = "Base Branch (leave empty for default branch)";
              key = "base";
            }
            {
              type = "menu";
              title = "Create as draft PR?";
              key = "draft";
              options = [
                {
                  name = "No";
                  value = "";
                }
                {
                  name = "Yes";
                  value = "--draft";
                }
              ];
            }
            {
              type = "menu";
              title = "Add Reviewers";
              key = "reviewers";
              options = [
                {
                  name = "CNS";
                  value = "--reviewer peterbornerup,farhadh,benjaminbruun";
                }
                {
                  name = "None";
                  value = "";
                }
              ];
            }
          ];
          command = "gh pr create --assignee @me --title \"{{.Form.title}}\" --fill {{ if ne .Form.base \"\" }}--base \"{{.Form.base}}\"{{ end }} {{.Form.draft}} {{ if eq .Form.reviewers \"other\" }}--reviewer \"{{.Form.customReviewers}}\"{{ else }}{{.Form.reviewers}}{{ end }}";
        }
        {
          key = "o";
          command = "gh repo view --web";
          context = "localBranches";
          description = "View Repo on GitHub";
          loadingText = "Opening GitHub - Repository ...";
        }
        {
          key = "O";
          command = "gh pr view --web";
          context = "localBranches";
          description = "View PR on GitHub";
          loadingText = "Opening GitHub - Pull request ...";
        }
        {
          key = "C";
          context = "global";
          description = "Create new conventional commit";
          loadingText = "Creating conventional commit...";
          prompts = [
            {
              type = "menu";
              key = "Type";
              title = "Type of change";
              options = [
                {
                  name = "feat";
                  description = "A new feature";
                  value = "feat";
                }
                {
                  name = "fix";
                  description = "A bug fix";
                  value = "fix";
                }
                {
                  name = "chore";
                  description = "Other changes that don't modify src or test files";
                  value = "chore";
                }
                {
                  name = "build";
                  description = "Changes that affect the build system or external dependencies";
                  value = "build";
                }
                {
                  name = "ci";
                  description = "Changes to CI configuration files and scripts";
                  value = "ci";
                }
                {
                  name = "docs";
                  description = "Documentation only changes";
                  value = "docs";
                }
                {
                  name = "perf";
                  description = "A code change that improves performance";
                  value = "perf";
                }
                {
                  name = "refactor";
                  description = "A code change that neither fixes a bug nor adds a feature";
                  value = "refactor";
                }
                {
                  name = "revert";
                  description = "Reverts a previous commit";
                  value = "revert";
                }
                {
                  name = "style";
                  description = "Changes that do not affect the meaning of the code";
                  value = "style";
                }
                {
                  name = "test";
                  description = "Adding missing tests or correcting existing tests";
                  value = "test";
                }
              ];
            }
            {
              type = "input";
              key = "Scope";
              title = "Scope";
            }
            {
              type = "menu";
              key = "Breaking";
              title = "Breaking change";
              options = [
                {
                  name = "no";
                  value = "";
                }
                {
                  name = "yes";
                  value = "!";
                }
              ];
            }
            {
              type = "input";
              key = "Message";
              title = "message";
            }
            {
              type = "confirm";
              key = "Confirm";
              title = "Commit";
              body = "Are you sure you want to commit?";
            }
          ];
          command = "git commit --message '{{.Form.Type}}{{ if .Form.Scope }}({{ .Form.Scope }}){{ end }}{{.Form.Breaking}}: {{.Form.Message}}'";
        }
        {
          key = "R";
          command = "git reset --soft HEAD~1";
          context = "files";
          description = "Undo last commit";
        }
      ];
    };
  };
}
