#!/bin/bash
# From: https://circleci.com/docs/1.0/nightly-builds/

_project=$1
_branch=$2
_circle_token=$3

if [ "$_circle_token" == "" ]; then
  echo "Skip triggering $_project"
  exit 0
fi

# Convert _project from "org/repo" to "gh/org/repo" for GitHub projects.
_project_slug="gh/${_project}"

# TODO: The old script uses build_parameters but v2 parameters must be declared in config.yml and are not the same.
# Minimal change here to keep existing parameters in the payload.
post_data=$(cat <<EOF
{
  "branch": "${_branch}",
  "parameters": {
    "TRIGGERED_BUILD": true,
    "ETA_BRANCH": "$4",
    "ETA_TAG": "$5",
    "ETA_PR": "$6"
  }
}
EOF
)

curl \
  --header "Accept: application/json" \
  --header "Content-Type: application/json" \
  --header "Circle-Token: ${_circle_token}" \
  --data "${post_data}" \
  --request POST https://circleci.com/api/v2/project/${_project_slug}/pipeline
