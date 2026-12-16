# Restoring output tracks

> 日本語版は [output-track-removal.ja.md](output-track-removal.ja.md) を参照してください.

When the last source releases a track and the original source is gone, the track waits for a source with the same UUID. Undo can bring back that source. Restoration applies only once.

`OBS_FRONTEND_EVENT_SCENE_COLLECTION_CLEANUP` clears waiting tracks. The plugin accepts no new waits until `OBS_FRONTEND_EVENT_SCENE_COLLECTION_CHANGED`. An empty output channel alone does not clear a wait.

Preset builds link obs-frontend-api. Builds without `ENABLE_FRONTEND_API` look up the event callbacks at module load. Check the event numbers in `src/plugin-main.c` against `enum obs_frontend_event` when updating OBS.

See [the README](../../README.md) for track routing.
