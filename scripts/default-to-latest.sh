#!/bin/bash

source "$(dirname "$0")/common.sh"

LATEST=$(ls "$ARCHIVE_DIR" | sort --version-sort | tail -n 1)
LATESTDIR=${ARCHIVE_DIR}/${LATEST}

pushd "$LATESTDIR"
cp -R * "${SITE_DIR}"
popd

available_javadoc_links=""
for archive in $(find "${ARCHIVE_DIR}" -maxdepth 1 -type d -name 'jenkins-*' | sort --version-sort -r); do
    version="${archive##*/jenkins-}"
	# First one is the latest Weekly release, while the other are LTS ones
	if [[ -z "${available_javadoc_links}" ]]; then
		available_javadoc_links="<a href="index-core.html">Latest Weekly (${version})</a>"
	else
	    available_javadoc_links="${available_javadoc_links}<br><a href=\"archive/jenkins-${version}/\">LTS ${version}</a>"
	fi
done

pushd "${SITE_DIR}"
mv index.html index-core.html
cat >index.html <<EOF
<!DOCTYPE html>
<html lang="en"><head><title>Jenkins Javadoc</title>
<meta http-equiv="content-type" content="text/html; charset=UTF-8"/>
<meta name="viewport" content="width=device-width, initial-scale=1"/>
<link rel="stylesheet" type="text/css" href="style.css"/>
</head><body><main class="cards">
<div class="card"><h2><a href="index-core.html">Jenkins core</a></h2><p>${available_javadoc_links}</p></div>
<a class="card" href="plugin/"><h2>Jenkins plugins</h2></a>
<a class="card" href="component/"><h2>Jenkins components</h2></a>
</main>
<footer><a href="https://github.com/jenkins-infra/javadoc">jenkins-infra/javadoc on GitHub</a></footer>
</body></html>
EOF
popd
cp "$(dirname "$0")/../resources/style.css" "${SITE_DIR}"

exit 0
