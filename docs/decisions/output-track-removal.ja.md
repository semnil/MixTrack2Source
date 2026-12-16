# 出力トラックの復元

> For the English version, see [output-track-removal.md](output-track-removal.md).

最後の音声ソースがトラックを手放したとき、外された側のソースがなければ、同じ UUID のソースが戻るのを待つ。元に戻す操作でそのソースが戻ると、トラックを一度だけ復元する。

`OBS_FRONTEND_EVENT_SCENE_COLLECTION_CLEANUP` で復元待ちを消す。`OBS_FRONTEND_EVENT_SCENE_COLLECTION_CHANGED` まで新たな復元待ちは作らない。出力チャンネルが空になっただけでは復元待ちを消さない。

プリセットでビルドすると obs-frontend-api をリンクする。`ENABLE_FRONTEND_API` がないビルドではモジュールの読み込み時にイベントのコールバックを探す。OBS を更新するときは `src/plugin-main.c` のイベント番号を `enum obs_frontend_event` と照合する。

出力先の設定は [README](../../README.ja.md) にある。
