# Restoring output tracks

> 日本語版は [output-track-removal.ja.md](output-track-removal.ja.md) を参照してください.

Several Mix Track Source instances can temporarily disable the same output track on a source. When the last instance releases the track, the plugin restores it on the original source. If that source is missing, the plugin records the track and the source's universally unique identifier (UUID). If Undo brings back a source with that UUID, the plugin restores the track once, unless another instance has already claimed it.

At `OBS_FRONTEND_EVENT_SCENE_COLLECTION_CLEANUP`, the plugin discards all pending restorations. It records no new ones until `OBS_FRONTEND_EVENT_SCENE_COLLECTION_CHANGED`. An empty output channel alone does not cancel a pending restoration.

Preset builds link obs-frontend-api. Builds without `ENABLE_FRONTEND_API` look up the event callbacks at module load. Check the event numbers in `src/plugin-main.c` against `enum obs_frontend_event` when updating OBS.

See [the README](../../README.md) for track routing.
