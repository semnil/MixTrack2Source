# 出力トラックの復元

> For the English version, see [output-track-removal.md](output-track-removal.md).

複数の Mix Track Source が、同じソースの同じ出力トラックを一時的に無効にすることがある。最後の Mix Track Source がそのトラックの使用を終えると、プラグインは元のソースの出力トラックを再び有効にする。元のソースがすでにない場合は、トラックとソースの一意の識別子 (UUID) を記録する。元に戻す操作で同じ UUID のソースが戻ると、そのトラックを一度だけ復元する。別の Mix Track Source が先にそのトラックを使い始めた場合は復元しない。

プラグインは `OBS_FRONTEND_EVENT_SCENE_COLLECTION_CLEANUP` で復元待ちの記録をすべて消す。`OBS_FRONTEND_EVENT_SCENE_COLLECTION_CHANGED` までは新たに記録しない。出力チャンネルが空になっただけでは、復元待ちの記録を消さない。

プリセットでビルドすると obs-frontend-api をリンクする。`ENABLE_FRONTEND_API` がないビルドではモジュールの読み込み時にイベントのコールバックを探す。OBS を更新するときは `src/plugin-main.c` のイベント番号を `enum obs_frontend_event` と照合する。

出力先の設定は [README](../../README.ja.md) にある。
