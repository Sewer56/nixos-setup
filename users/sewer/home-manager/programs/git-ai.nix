# This module makes a wrapper `git-ai`; for commits where I wasn't 100% involved
# in with every line.
#
# For 'labs' projects. These are experiments, hosted under a separate GitHub org
# where LLM generated code for experiments are committed. They're committed under
# a separate account as I only commit under my main if every line was reviewed.
#
# That is 'accountability'.
{
  config,
  pkgs,
  ...
}: {
  home.packages = [
    (pkgs.writeShellApplication {
      name = "git-ai";
      runtimeInputs = [config.programs.git.package pkgs.openssh];
      text = ''
        export GIT_AUTHOR_NAME=Sewer0x38
        export GIT_AUTHOR_EMAIL=372499614+Sewer0x38@users.noreply.github.com
        export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME"
        export GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"

        exec git \
          -c user.name="$GIT_AUTHOR_NAME" \
          -c user.email="$GIT_AUTHOR_EMAIL" \
          -c gpg.format=ssh \
          -c user.signingKey="$HOME/.ssh/id_github_bot" \
          -c commit.gpgSign=true \
          -c tag.gpgSign=true \
          "$@"
      '';
    })
  ];
}
