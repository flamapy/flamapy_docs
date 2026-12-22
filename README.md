
# flamapy-docs

```
docker compose up -d --build
```

You can see the docs in `localhost:4001`

This shows the version of the current branch only, without the version selector.

## Versions

The published site has one copy of the documentation per version (`/2.9/`, `/3.0/`...).
`versions.json` lists them from newest to oldest, with the branch or tag each one is built from and
which one is `stable`. The repository only has two branches: `develop` has the version in
development and `main` the stable one; older versions are tags. Addresses without a version (`/tool/cmd`) redirect to the stable one, the versions
listed before it are shown as in development, and the ones after it as old.

To build the whole site as it is published (needs Ruby 3.3 and `bundle install`):

```
bundle exec ruby bin/build_versions.rb          # committed changes only
bundle exec ruby -run -e httpd _site -p 4001
```

- **Changing the pages of the version in development**: commit to `develop`. Pushing it publishes
  the site again.
- **Changing the pages of the stable version**: commit to `main`, and merge `main` into `develop` if
  the change also applies there. Do not merge `develop` into `main` until the release.
- **Links**: write them from the root (`/tool/cmd`) or with `{{ site.baseurl }}`; the build adds the
  version.
- **The selector, the banner and the link rewriting** always come from `main`, also for the other
  versions (`SHARED` in `bin/build_versions.rb`).
- **Changing the pages of an old version**: commit on top of its tag, tag the result
  (`docs-2.9.1`) and set it as the `ref` in `versions.json`, on `main`.
- **Releasing a version** (3.0 as the example):
  1. tag `main` as `docs-2.9` and push the tag;
  2. on `develop`, edit `versions.json`: `stable` is `3.0`, the `ref` of 3.0 is `main` and that of
     2.9 is `docs-2.9`;
  3. merge `develop` into `main`;
  4. when the work on 3.1 starts, add it to `versions.json` on `main`, with `develop` as its `ref`.
