# Exmod ｜ 人物の動きで遊ぶ222種類の映像エフェクト

**日本語** · [English](README.en.md)

WebカメラやMP4の人物を背景から切り抜き、動きに合わせて映像を描き替えるUnityプロジェクトです。好きな演出を固定したり、120 BPMで自動的に切り替えたりできます。[keijiro/exmod](https://github.com/keijiro/exmod) の3ブランチをひとつにまとめ、Windowsの人物認識と新作64種類を追加しました。

> **光の点滅にご注意ください。** Shuffleでは高コントラストの映像が短い間隔で切り替わります。

## 仕組みと描画の担当

**演出の絵を作るのはGPU上のシェーダーです。** [OutputDisplay.Render()](Assets/Demo/OutputDisplay.cs) が使う演出を決め、完成した画像を [DemoView.SetImage()](Assets/Demo/DemoView.cs) がUnityのUI Toolkitに渡します。人物認識は、どの画素が人物か、顔や手がどこにあるかを調べる役目です。

```text
Webカメラ / MP4
  ↓ DemoInput.TryGetFrame → DemoController.Update
PresentationPipeline.Tick
  ↓ RVM → 人物の透明度    MoveNet → 顔・肩・手首などの座標
OutputDisplay.Present → 最新の人物映像を保持
  ↓
OutputDisplay.Render → 固定選択またはBeatSequenceで演出を決定
  ↓ GPUで描画
CompositeTexture → DemoController → DemoView.SetImage
  ↓
UI Toolkit の Image → Gameビュー
```

### 映像が更新されるタイミング

- **新しい人物映像が届いたとき**　Windowsでは [WindowsInference.Tick()](Assets/Demo/WindowsInference.cs) がカメラの色（RGB）とRVMの人物マスク（A）を組み合わせた画像を `Present()` に渡します。背景はAが0に近く、人物は1に近くなります。MoveNetの関節座標は別に `ObserveWindows()` に渡し、[PortraitFraming](Assets/Demo/PortraitFraming.cs) が顔や手の位置をなめらかに追います。
- **画面を描くたび**　[PresentationPipeline.Tick()](Assets/Demo/PresentationPipeline.cs) が `Render()` を呼びます。最初の人物映像が届くまでは描画を待ちます。以降は推論中でも前回の映像を使い、新しい時刻 `_Clock` で泡などを動かします。Shuffleの切り替えは [BeatSequence](Assets/Demo/BeatSequence.cs) が担当します。

### 演出のコードを探す

| 番号 | 描画を指示する場所 | 絵柄を決める場所 |
|---|---|---|
| 1–80 | [OutputDisplay.Render](Assets/Demo/OutputDisplay.cs) | [Exmod.shader](Assets/Demo/Exmod.shader) のパスと [Prints](Assets/Demo/Prints) の関数 |
| 81–123 | [Opus の EffectDirector.Tick](Assets/Opus/EffectDirector.cs) | [Opus のシェーダー](Assets/Opus/Resources/Opus/Shaders) で作業用画像を描き、出力に転送 |
| 124–158 | [Sonnet の EffectDirector.Render](Assets/Demo/Sonnet/EffectDirector.cs) | [Sonnet のシェーダー](Assets/Demo/Sonnet/Resources/Sonnet) で出力に描画 |
| 159–222 | [OutputDisplay.Render](Assets/Demo/OutputDisplay.cs) | [Resources](Assets/Demo/Resources) のカテゴリ名と同じ `.shader` から [Prints](Assets/Demo/Prints) の同名の `.hlsl` を呼び出す |

### 例・200番 LatteArt を描くまで

1. Dinerの先頭は199番です。200番を選ぶと、C#は0から数えたパス番号1を使います。
2. [Diner.shader](Assets/Demo/Resources/Diner.shader) の `Name "LatteArt"` が、共通の頂点処理 [VertPrint](Assets/Demo/Prints/Screen.hlsl) と画素ごとの処理 [FragLatteArt](Assets/Demo/Prints/Diner.hlsl) を指定します。
3. `Graphics.Blit` が人物映像を `_MainTex` として渡します。GPUは各画素で人物の明暗と透明度から泡の色を決め、時間で葉模様を動かし、結果を `_compositeTexture` に書き込みます。**絵柄を変えたいときは FragLatteArt を編集します。**
4. `CompositeTexture` は完成画像を返します。[DemoController.Update()](Assets/Demo/DemoController.cs) がこれを `DemoView.SetImage()` に渡し、`_compositeImage.image` に設定します。最後にGameビューへ表示するのはUI Toolkitです。

## このフォークで依頼されたことと実装したこと

原作は、複数のコーディングエージェントが同じ課題からどんな演出を作るかを比較するプロジェクトです。このフォークは、利用者がWindowsのカメラでそれらを一度に試せるようにするところから始まりました。

1. **Mac向けのAstra版をWindowsで動かす。** 元の経路ではRVMがMetalを必要とし、推論が完了しないと `Present()` に映像が届かず、Gameビューに何も描かれませんでした。まず入力と描画の経路を切り分け、最終的にWindowsではONNX RuntimeでRVMとMoveNetを実行する構成にしました。macOSではCore MLとMetalの経路を維持しています。
2. **映像が映るだけで終わらせず、元の80種類を描画する。** 入力の直接コピーを成功とせず、人物マスク、輪郭の距離場、過去フレーム、姿勢情報を使う演出を確認しました。たとえばNewsprintは明暗、Topographyは輪郭、Afterimageは履歴を使います。推論の合間にも描画を続け、ビートとアニメーションを進めます。
3. **ブランチを切り替えずに全作品を選ぶ。** Astra 80種類にOpus 43種類とSonnet 35種類を統合。共通の入力、人物認識、時計を使い、個別選択とShuffleの両方に対応しました。
4. **既存の順番を保ち、独自の演出を8種類ずつ追加する。** 158種類からNocturneで166、Signalで174、Atelierで182、Matsuriで190、Workshopで198、Dinerで206、Arenaで214、Voyageで222種類へ拡張しました。新作はライブカメラで確認し、各セットのコンタクトシートを作成しました。撮影画像は公開リポジトリに含めていません。

## Windowsで起動する

Unity **6000.7.1f1**、Python **3.11**（`py` ランチャー付き）、PowerShellを使用します。初回はパッケージとモデルのダウンロードにインターネット接続が必要です。

```powershell
git clone -b windows-astra https://github.com/kumi0708/exmod.git
cd exmod
./Windows/setup.ps1
```

1. セットアップが終わったらUnity Hubでプロジェクトを開き、パッケージの読み込みを待ちます。
2. `Assets/Main.unity` を開いて再生し、カメラへのアクセスを許可します。動画を使う場合は再生前にMP4を `Assets/StreamingAssets/` に置きます。
3. 映像をクリックして操作パネルを表示し、入力、カテゴリ、演出の順で選びます。最新作を試すには **Codex / Voyage** を選びます。

[セットアップ](Windows/setup.ps1)は `Library/InferenceEnv` に仮想環境を作成し、[RVM MobileNetV3](https://github.com/PeterL1n/RobustVideoMatting/releases/tag/v1.0.0) と [MoveNet Lightning](https://huggingface.co/Xenova/movenet-singlepose-lightning) を取得します。`Library` を削除した場合は再実行してください。

**Windows Player** はプロジェクト直下の `Builds/Nocturne/` など、ルートから2階層下にビルドするとプロジェクト内の推論環境を参照できます。別の場所に移す場合は実行ファイルと同じ階層に `Windows/` をコピーし、そこでセットアップを実行してください。実行ファイル単体には推論環境が含まれません。

**macOS** ではMetalを使用し、同じシーンを再生します。[RVM](https://github.com/keijiro/unity-rvm-coreml) と [MoveNet](https://github.com/keijiro/unity-movenet-coreml) のCore ML版を使用するため、Windows用セットアップは不要です。

## 演出を選ぶ

**All editions** で全222枠、各カテゴリでその中の演出だけを選べます。最後のメニューで演出名を選ぶと固定され、**Shuffle** に戻すと自動で切り替わります。入力は記憶され、カテゴリを変えると演出の順番がリセットされます。

| 番号 | カテゴリ | 数 | 代表例 |
|---|---|---:|---|
| 1–80 | [GPT-6.3 Astra](https://github.com/keijiro/exmod/tree/6-3-astra) | 80 | Newsprint、Topography、Afterimage |
| 81–123 | [Claude Opus 5.6](https://github.com/keijiro/exmod/tree/opus-5-6) | 43 | LatticeSphere、HexFlip、CandyKnot |
| 124–158 | [Claude Sonnet 5.6](https://github.com/keijiro/exmod/tree/sonnet-5-6) | 35 | Melt、Sticker、Badge |
| 159–166 | [Codex / Nocturne](Assets/Demo/Prints/Nocturne.hlsl) | 8 | オーロラ、ステンドグラス、手首から走る稲妻 |
| 167–174 | [Codex / Signal](Assets/Demo/Prints/Signal.hlsl) | 8 | 文字端末、都市の二重露光、星座 |
| 175–182 | [Codex / Atelier](Assets/Demo/Prints/Atelier.hlsl) | 8 | 劇場、宇宙服、砂の粒子、招き猫 |
| 183–190 | [Codex / Matsuri](Assets/Demo/Prints/Matsuri.hlsl) | 8 | 花火、鯉のぼり、折り鶴、花筏 |
| 191–198 | [Codex / Workshop](Assets/Demo/Prints/Workshop.hlsl) | 8 | 歯車、電子回路、砂鉄、風洞 |
| 199–206 | [Codex / Diner](Assets/Demo/Prints/Diner.hlsl) | 8 | 目玉焼き、ラテアート、回転寿司、ジェラート |
| 207–214 | [Codex / Arena](Assets/Demo/Prints/Arena.hlsl) | 8 | テニス、ボウリング、バスケットボール、水泳 |
| 215–222 | [Codex / Voyage](Assets/Demo/Prints/Voyage.hlsl) | 8 | 気球、ピラミッド、灯台、蒸気機関車 |

原作の異なるブランチにある同名・同テーマの別実装も個別に数えています。無音の内部時計は120 BPMで、4分音符ごとに切り替わります。**Output** のInspectorで裏拍の切り替え確率（Offbeat Chance、初期値35%）とAstraの配色変更確率（Palette Chance、初期値32%）を調整できます。

## 新作 Voyage

| 番号 | 演出 | 見どころ | 編集する関数 |
|---|---|---|---|
| 215 | BalloonFest | 朝焼けの空を色とりどりの気球が人物の前後で上下する | [`FragBalloonFest`](Assets/Demo/Prints/Voyage.hlsl#L35) |
| 216 | Giza | 陽炎で揺れるピラミッドと砂丘の間に人物が浮かぶ | [`FragGiza`](Assets/Demo/Prints/Voyage.hlsl#L50) |
| 217 | Cableway | 雪山を背景に赤と黄のゴンドラがすれ違う | [`FragCableway`](Assets/Demo/Prints/Voyage.hlsl#L71) |
| 218 | Beacon | 灯台の光が海と人物の上を往復する | [`FragBeacon`](Assets/Demo/Prints/Voyage.hlsl#L96) |
| 219 | Airliner | 飛行機の窓に人物が映り、翼の向こうに雲が流れる | [`FragAirliner`](Assets/Demo/Prints/Voyage.hlsl#L113) |
| 220 | IceShelf | 氷の上でペンギンの群れが体を揺らす | [`FragIceShelf`](Assets/Demo/Prints/Voyage.hlsl#L133) |
| 221 | SteamRail | 夕暮れの人物の手前を蒸気機関車が煙を上げて走る | [`FragSteamRail`](Assets/Demo/Prints/Voyage.hlsl#L153) |
| 222 | PalmBeach | ヤシの葉が揺れ、海面に夕日がきらめく | [`FragPalmBeach`](Assets/Demo/Prints/Voyage.hlsl#L182) |

## Arena

| 番号 | 演出 | 見どころ | 編集する関数 |
|---|---|---|---|
| 207 | Rally | テニスボールがネットを越えて左右を往復する | [`FragRally`](Assets/Demo/Prints/Arena.hlsl#L22) |
| 208 | Tenpin | 転がるボールが並んだピンを跳ね飛ばす | [`FragTenpin`](Assets/Demo/Prints/Arena.hlsl#L39) |
| 209 | Fastball | 赤い縫い目のある野球ボールに人物をプリントする | [`FragFastball`](Assets/Demo/Prints/Arena.hlsl#L63) |
| 210 | CueTable | キューが白球を突き、三角形に並んだ球が散る | [`FragCueTable`](Assets/Demo/Prints/Arena.hlsl#L78) |
| 211 | Ringside | リングの両側から赤と青のグローブが交互に飛び出す | [`FragRingside`](Assets/Demo/Prints/Arena.hlsl#L103) |
| 212 | Swish | 回転するバスケットボールが弧を描いてネットを通る | [`FragSwish`](Assets/Demo/Prints/Arena.hlsl#L128) |
| 213 | LapPool | 揺れるコースロープの間で水面の光が人物を横切る | [`FragLapPool`](Assets/Demo/Prints/Arena.hlsl#L146) |
| 214 | Podium | 人物を刻んだ金銀銅のメダルに光が走る | [`FragPodium`](Assets/Demo/Prints/Arena.hlsl#L161) |

## Diner

見た目を変えるには [Diner.hlsl](Assets/Demo/Prints/Diner.hlsl) の下表の関数を編集します。関数名から該当行へ移動できます。新しい演出を追加する場合は [Diner.shader](Assets/Demo/Resources/Diner.shader) の末尾にも名前付きの `Pass` を追加し、`#pragma fragment` で新しい関数を指定します。

| 番号 | 演出 | 見どころ | 編集する関数 |
|---|---|---| --- |
| 199 | SunnySide | フライパンで揺れる目玉焼きの黄身に顔が映る | [`FragSunnySide`](Assets/Demo/Prints/Diner.hlsl#L30) |
| 200 | LatteArt | コーヒーの泡が人物の明暗を描き、カップの縁で葉模様が波打つ | [`FragLatteArt`](Assets/Demo/Prints/Diner.hlsl#L49) |
| 201 | Popcorn | 赤白の容器からポップコーンが弧を描いて飛び出す | [`FragPopcorn`](Assets/Demo/Prints/Diner.hlsl#L71) |
| 202 | Honeycomb | 琥珀色の蜂の巣を背景にミツバチが人物の前を飛び回る | [`FragHoneycomb`](Assets/Demo/Prints/Diner.hlsl#L95) |
| 203 | SodaPop | ストローを挿したソーダの中で、人物が揺れながら気泡に包まれる | [`FragSodaPop`](Assets/Demo/Prints/Diner.hlsl#L121) |
| 204 | SushiBar | サーモンと玉子の握りが上下のレーンを逆方向に流れる | [`FragSushiBar`](Assets/Demo/Prints/Diner.hlsl#L146) |
| 205 | Gelato | チェリーを載せた三段アイスの一番上に顔が現れる | [`FragGelato`](Assets/Demo/Prints/Diner.hlsl#L170) |
| 206 | PizzaSpin | 回転するピザの各ピースが人物像を分割しながら開閉する | [`FragPizzaSpin`](Assets/Demo/Prints/Diner.hlsl#L193) |

## Workshop

| 番号 | 演出 | 見どころ |
|---|---|---|
| 191 | Clockwork | 真鍮と鋼の歯車が人物の左右で逆方向に回転する |
| 192 | Circuitry | 基板の配線を光が走り、人物の輪郭が金色に浮かぶ |
| 193 | PinScreen | 人物の明暗に応じて金属ピンがせり出し、立体的な肖像を作る |
| 194 | IronDust | 回転する赤と青の磁極に合わせて砂鉄の向きが変わる |
| 195 | Cradle | ニュートンのゆりかごの金属球に人物が映り込む |
| 196 | Foundry | 溶けた金属の液面が上下し、火の粉が舞う |
| 197 | ChainDrive | 黄と黒の警戒色を背景に金属チェーンが人物の前後を走る |
| 198 | WindTunnel | 風洞の流線が人物の輪郭に近づくと曲がり、色を変える |

## Matsuri

| 番号 | 演出 | 見どころ |
|---|---|---|
| 183 | Hanabi | 夜空に色とりどりの花火が開き、人物の輪郭が金色に光る |
| 184 | Koinobori | 鱗模様の鯉のぼりが人物の左右で風を受ける |
| 185 | Daruma | 身体の動きに追従する赤いだるまの顔に自分が映る |
| 186 | Seigaiha | 藍と青緑の青海波が、朱と墨で描いた人物の後ろでうねる |
| 187 | Chochin | 二重に連なる提灯が揺れ、人物を暖色で縁取る |
| 188 | Orizuru | 折り目に明暗をつけた紅白の折り鶴が羽ばたく |
| 189 | Shoji | 障子の向こうを光が移動し、人物の影が和紙に浮かぶ |
| 190 | Hanaikada | 桜の花びらが舞い、水面に映る人物が波で揺れる |

## Atelier

| 番号 | 演出 | 見どころ |
|---|---|---|
| 175 | GrandDrape | 赤い緞帳が開閉し、スポットライトが人物を照らす |
| 176 | Moonwalk | 顔の位置を追い、地球を背景に金色のバイザーへ映す |
| 177 | Sirocco | 砂粒になった人物の一部が風に流れる |
| 178 | Medusa | 水中で発光するクラゲが人物の前を漂う |
| 179 | Citrus | 白く縁取った人物の後ろで柑橘の輪切りが回る |
| 180 | Blueprint | 製図用の目盛りと走査線が人物の輪郭を描き出す |
| 181 | Marbling | 顔の明暗に沿って色の層が流れ、マーブル模様を作る |
| 182 | Maneki | 動く猫耳、ひげ、金の鈴を重ねる招き猫風の演出 |

## 実行環境と検証範囲

[WindowsInference.cs](Assets/Demo/WindowsInference.cs) は640×360のフレームを標準入出力で[ローカルのPythonプロセス](Windows/inference.py)とやり取りします。CPUで人物のアルファマスクと17点の姿勢を推定し、[PresentationPipeline](Assets/Demo/PresentationPipeline.cs) と [OutputDisplay](Assets/Demo/OutputDisplay.cs) が描画を進めます。カメラ映像を外部の推論サービスには送信しません。

統合時にはAstra・Opus・Sonnetの158枠の選択と出力を確認しました。Nocturne、Signal、Atelier、Matsuri、Workshop、Diner、Arenaもそれぞれ追加時にライブ映像で検証しました。

VoyageはWindows版Unity EditorのDirect3D 12でUnity CLIから8種類を個別に選択しました。実写の人物検出、入力との差、時間経過による画素変化、選択したシェーダーパスと表示用テクスチャの一致、浮動小数点出力の不正値を確認し、8種類すべてが合格しました。Shuffleでの切り替えも確認しました。この検証は222種類全件の再試験や、最新のStandaloneビルド、macOSでの試験を含みません。

## 演出を追加するには

Astraの演出は `Assets/Demo/Prints` にフラグメント関数を置き、[Exmod.shader](Assets/Demo/Exmod.shader) に名前付きパスを追加します。距離場を使う場合は `Contours` タグを `On` にします。共通の座標変換は [Screen.hlsl](Assets/Demo/Prints/Screen.hlsl)、時計と配色は [BeatSequence.cs](Assets/Demo/BeatSequence.cs) にあります。既存番号を維持するなら末尾の [Voyage.shader](Assets/Demo/Resources/Voyage.shader) にパスを追加します。
