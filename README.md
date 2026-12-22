
# flamapy-docs

```
docker compose up -d --build
```

You can see the docs in `localhost:4001`

This shows the version of the current branch only, without the version selector.

## Versions

The published site has one copy of the documentation per version (`/2.9/`, `/3.0/`...).
`versions.json` lists them from newest to oldest, with the branch each one is built from and which
one is `stable`. Addresses without a version (`/tool/cmd`) redirect to the stable one, the versions
listed before it are shown as in development, and the ones after it as old.

To build the whole site as it is published (needs Ruby 3.3 and `bundle install`):

```
bundle exec ruby bin/build_versions.rb          # committed changes only
bundle exec ruby -run -e httpd _site -p 4001
```

- **Changing the pages of a version**: commit to its branch. The stable version goes through
  `develop` and is published from `main`; the others have a `docs-X.Y` branch, and pushing to it
  publishes the site again.
- **Links**: write them from the root (`/tool/cmd`) or with `{{ site.baseurl }}`; the build adds the
  version.
- **The selector, the banner and the link rewriting** always come from `main`, also for the other
  versions (`SHARED` in `bin/build_versions.rb`).
- **Releasing a version** (3.0 as the example):
  1. create `docs-2.9` from `main` and push it;
  2. merge `docs-3.0` into `develop`;
  3. in `versions.json`, set `stable` to `3.0`, the `ref` of 3.0 to `main` and that of 2.9 to
     `docs-2.9`;
  4. merge `develop` into `main`. `docs-3.0` can then be deleted.
