# Private static source build

This generic build helper copies the `site/` directory of a private GitHub repository to `dist/`, using a repository-specific read-only deploy key. It contains no site files or credentials.

On Render, set the build command to `bash build.sh`, the publish directory to `dist`, and `SKIP_INSTALL_DEPS=true`. Set `SOURCE_REPOSITORY` to `owner/repo`, `SOURCE_BRANCH` if not `main`, and `SOURCE_KEY_B64` to the base64 form of the repository-specific private deploy key in the service's private environment settings. Never commit the key. The build pins GitHub's published SSH host key and uses GitHub's official SSH endpoint over port 443.
