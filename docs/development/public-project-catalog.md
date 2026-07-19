# Public project catalog snapshot

AllCheck bundles a static catalog for its optional **More by Me** screen. It is
not fetched at runtime, so the screen works offline and has stable App Review
behavior on iOS.

## Upstream source

- Manual: `/Users/guolite/GitHub/PersonalSite/docs/public-project-catalog.md`
- iOS-ready snapshot: `/Users/guolite/GitHub/PersonalSite/exports/ios-projects.json`
- Icon source directory: `/Users/guolite/GitHub/PersonalSite/public/works/`
- Public fallback: <https://www.gallantguo.com/projects-ios.json>

The PersonalSite source of truth is
`/Users/guolite/GitHub/PersonalSite/app/data/projects.json`. Update it there
and run `npm run projects:export` in PersonalSite before refreshing this app.

## Bundled destinations in AllCheck

- Snapshot: `assets/project_catalog/projects-ios.json`
- Icons: `assets/project_catalog/icons/`
- Loader and localization mapping:
  `lib/src/about/public_project_catalog.dart`
- Presentation: `lib/src/about/more_projects_screen.dart`

When refreshing, copy the iOS snapshot and every icon filename it references.
Keep the current app filtered by catalog id `allcheck`; do not remove that
entry from the snapshot itself.
