# 猫箱与星野竞品研究

[决策简版与五个名字](05-竞品与命名.md) · 2027 年 1 月 1 日 · Android

**建议把「同一段相遇，不止一种结局」做成月光酒馆的第一屏。** 猫箱的强项是从一张角色图直接进入对话，星野的强项是让角色积累可翻阅的生活内容。月光酒馆可以把两者串起来：看到开场，做一次选择，下次回来还能认出自己走的是哪条线。

- 在 2 张首页样本里，猫箱把屏幕给了一个角色，星野同时展示了 4 张主要卡片。前者适合已经被吸引的人，后者适合还在比较的人。
- 猫箱这次实测出现 4 条发布通知。两位角色各发两条，且互相评论。用户即使没发帖，也能看见关系变化。
- 星野样本里有 3 篇已有日记，更新另有开关与报价。对月光酒馆，最值得借用的是把「读旧文」和「生成新文」分开。
- 以上来自 355 张去重实截和两包客户端资料，能支持界面决策，不能证明哪种设计留存更高。

## 发现与开聊

| 猫箱 | 星野 |
|---|---|
| <img src="../2027-01-01-android-captures/maoxiang/12-recommend.png" width="235" alt="猫箱界面"> | <img src="../2027-01-01-android-captures/xingye/19-home.png" width="235" alt="星野界面"> |

猫箱在深色大图上叠加频道、开场气泡和底部输入条，点赞等动作在右下。用户能直接接话，代价是比较角色需要逐一切换。星野把频道和二级筛选放在顶端，深色双列卡用封面、名称、简介和热度辅助选择。信息更密，开场语气却要进下一层才容易判断。

**建议**：首次打开「发现」保留可比较的角色卡，把热度位换成一句典型对白。本地角色不需要虚构热榜。点卡后展开立绘和完整开场，主按钮「开始对话」，次入口「查看设定」。尚未配置模型时明确标出「可预览，发送前需连接模型」。配置返回不自动发送。

## 创作与预览

| 猫箱 | 星野 |
|---|---|
| <img src="../2027-01-01-android-captures/deep-dive/maoxiang/005-custom-role.png" width="235" alt="猫箱界面"> | <img src="../2027-01-01-android-captures/deep-dive/xingye/014-agent-empty.png" width="235" alt="星野界面"> |

猫箱的完整表单是浅底白块，先写名字、设定、开场白，底部黄色发布按钮抢眼。它的[群聊模板](../2027-01-01-android-captures/deep-dive/maoxiang/031-group-template.png)改变要填写的内容。星野用深色分组，先形象和音色，再到人设；未完成时底部按钮暗显。[对话模板](../2027-01-01-android-captures/deep-dive/xingye/047-dialog-preview.png)则用一来一回的气泡说明角色怎么说话。前者帮人搭故事，后者帮人判断声音是否像这个角色。

建议新建页给「导入角色卡」「一句话起稿」「完整编辑」三条路。写作页只显角色名、开场和「给模型看的设定」，旁边给「读者看到的简介」。导入时预览会改哪些字段，默认另存副本。保存草稿不等于已能开聊，缺开场就直说缺什么。别把星野的隐身直接译成仅自己可见，也别把本地保存称作发布。

还有一个可直接借用的细节：[猫箱混音](../2027-01-01-android-captures/deep-dive/maoxiang/015-voice-overlay.png)覆盖候选列表，[星野混音](../2027-01-01-android-captures/deep-dive/xingye/037-voice-reopen.png)把列表向下推。前者最多选 3 项，后者 4 项，收起再开都保留强度。月光酒馆即使暂不做混音，也该让预设编辑器显示已选项、保留调整值，替换前说明影响。界面强度并不说明底层合成比例。

## 聊天与角色空间

| 猫箱 | 星野 |
|---|---|
| <img src="../2027-01-01-android-captures/deep-dive/maoxiang/041-chat-tools-after.png" width="235" alt="猫箱界面"> | <img src="../2027-01-01-android-captures/deep-dive/xingye/078-lika-phone.png" width="235" alt="星野界面"> |

猫箱把立绘、半透明对白和两排工具放在一起。用户能一眼看到回溯、转换、手机聊天，但「手机聊天」是发消息，「查 Ta 手机」却是另一项有报价的指令。星野把时间、音乐、图片、日记摘要和应用图标排成模拟桌面；它适合探索，也会让只想找某篇日记的人多翻几层。星野的[存档选择](../2027-01-01-android-captures/deep-dive/xingye/064-phone-saves.png)与切换角色是两件事，值得保留这个区别。

月光酒馆已有气泡聊天与视觉小说两种阅读方式。把「怎么显示」留给书本图标，把「改写剧情」留在消息旁，把「回顾故事」放进历史。具体例子：长按「列车就要开了」→ 从这里分线 → 命名「留下」→ 确认是否继承本线记忆。回到历史，原线「上车」和新线「留下」并排显示分歧前的原话及各自最后一句。相同角色也能分辨。

## 动态与日记

| 猫箱 | 星野 |
|---|---|
| <img src="../2027-01-01-android-captures/maoxiang/86-bailuoqing-tea.png" width="235" alt="猫箱界面"> | <img src="../2027-01-01-android-captures/xingye/33-moments-unread.png" width="235" alt="星野界面"> |

猫箱的浅色时间线把作者、正文、图片和另一位角色的评论排在一起。桂花茶这条最能说明设计价值：另一位角色直接回应了花香，用户看见的是两人认识的证据，而不是两段互不相干的独白。[书签帖](../2027-01-01-android-captures/maoxiang/94-xulinyan-bookmark.png)则能看到反向互动。邀请后可离开等待，[四条通知](../2027-01-01-android-captures/maoxiang/102-four-post-notifications.png)能逐条打开，[返回聊过](../2027-01-01-android-captures/maoxiang/127-chats-badges-cleared.png)数字角标消失。通知时间不等于故事里标注的日期。

星野在暗色信息流里用紫色遮罩和「查看」集中提示未读，能制造悬念，也遮住了用户判断内容价值所需的正文。另一路是[日记列表](../2027-01-01-android-captures/deep-dive/xingye/081-lika-diary-list.png)和[更新设置](../2027-01-01-android-captures/deep-dive/xingye/086-lika-diary-updates.png)：已有内容可翻读，自动更新处于关闭状态，界面显示每次 200 钻。猫箱[看 Ta 日记](../2027-01-01-android-captures/deep-dive/maoxiang/044-command-diary.png)显示 100 猫粮。动作不同、币种不同，不能据此比较便宜多少。

**建议先试一篇本线日记**：用户多选对话，预览来源，主动生成；成文标出角色视角、线路和原话入口。旧文在本地打开，不重新请求模型。取消或失败保留选句，失败不显示成「暂无记录」。日记是角色的理解，不自动当成世界事实。等用户确实会翻看，再试同线角色互评；没有共同经历的角色不加入，禁止跨线剧透。

## 代码与界面互证

| 证据 | 本轮复核 | 能说明什么 |
|---|---|---|
| [猫箱入口追溯](code-evidence/maoxiang-code-trace-spec.md) | APK 的 classes18.dex、classes24.dex 可检出 getFriendCircleStatus 和 FriendCircleStatus。既有反汇编记录将 Disabled、Initializing、Enabled 分别指向欢迎、载入、动态流 | 符合实截中的载入和可退出等待；入口查询失败应提供重试，不能误判成尚未开通。主页面由远端下发，画面判断以实截为准 |
| [星野三轨追溯](code-evidence/xingye-code-trace-spec.md) | 在 APK 内 index-BPTlUhHm.js 直接读到 trigger_private_social_moment 的 POST 调用，即主动请求角色发动态 | 专属朋友圈、公开社区帖子、视频时刻是不同用途。存在调用代码不代表本次成功生成，也不证明自动更新频次 |
| [月光酒馆实现](../../apps/flutter_app/lib/state/app_state.dart#L916) | branchFromMessage 复制到分歧消息为止，另建会话，保存父会话、分歧消息、最后一句、存档备注及继承选项 | 第一版可以读本地信息拼出续聊卡，不需要模型先替用户总结。旧档字段缺失时用已有标题和「继续」兜底 |
| [现有操作](../../README.md#L66) | 历史、局部记忆、阅读切换和定向重说已有入口 | 本轮提议是改变入口和增加回顾能力，不是再造一套存档 |

这里的竞品代码是安装包内的编译产物、随包网页脚本和既有反编译追溯，不是厂商完整工程或服务端源码。星野远端手机页的具体排版来自实截。未重做全部反编译。

## 实施顺序

| 阶段 | 做什么 | 怎么判断是否值得继续 |
|---|---|---|
| 先做续聊 | 首屏最近存档、线路名、最后一句、继续及其他存档；空档展示发现 | 同一角色准备两个结局，次日指定一个让人找。比较当前版和改版首次选对人数／尝试人数，并记录找回耗时中位数。串线、覆盖旧档均阻断上线 |
| 再做首聊 | 本地预览、缺连接提示、配置后回到原草稿 | 分开观察已有连接和未配置用户。首次获得完整回复人数／进入角色预览人数；额外检查退出配置后草稿是否仍在 |
| 小范围试日记 | 手动生成、来源回跳、按线保存、默认关闭自动更新 | 首次生成后七天内另一天重读的人数／已满七天观察期的首次生成人数。同步看删除、重试和模型调用次数，避免把反复失败当参与 |

用自愿参加的体验任务记录结果即可，不采集聊天正文。三项都没有现成基线，不能把建议写成已验证增长。命名也单独测试：现名与[五个候选](05-竞品与命名.md)使用同一封面和副标题，随机展示一个，先听用途复述，再看隔日能否正确输入。现名识别更好就保留。

## 样本与复算

[原图索引](../2027-01-01-android-captures/android-ui-v4-index.csv)一行代表一张去重截图。北京时间 2027-01-01 13:27:27 至 14:44:25，Pixel 7 模拟器，Android 15，1080 × 2400。12 列均无缺失，路径和文件指纹各有 355 个不同值，原图逐一计算指纹后与索引不符的为 0。画面名称只有 352 个不同值，不能用名称去重。

| 应用 | 前批 | 深入批 | 合计 | 深入批操作路径 |
|---|---:|---:|---:|---:|
| 猫箱 2.39.0 | 127 | 68 | 195 | 13 |
| 星野 2.65.213 | 72 | 88 | 160 | 10 |
| 合计 | 199 | 156 | 355 | 23 |

复核结果：可用于当前版本的设计比较。按目录另数得猫箱 196 个文件、星野 160 个；猫箱 88-return-to-tea 与 86-bailuoqing-tea 指纹相同，索引只保留后者。[操作表](../2027-01-01-android-captures/deep-dive/flows.csv)的 168 步允许复用截图，全部能对应索引。另见[18 项对照](../2027-01-01-android-captures/deep-dive/comparisons.csv)和[猫箱互动记录](../2027-01-01-android-captures/moments-flows.csv)。统计不含结构图、推测图和代码还原图。抽看关键画面，未逐张重新操作。截图数反映取样，不代表功能多少。未实测付费后、过期后、系统推送或不同账号的开放范围。

在仓库根目录用安装了 pandas 的 Python 运行，读取既有截图和两个 APK，不发起网络请求。

```python
from pathlib import Path
from hashlib import sha256
from zipfile import ZipFile
import pandas as pd
p = Path('design/2027-01-01-android-captures')
d = pd.read_csv(p/'android-ui-v4-index.csv')
print(d.agg(['count','nunique']).T, d['截屏时间 UTC+8'].agg(['min','max']))
print(pd.crosstab(d['应用'], d['原图'].str.startswith('deep-dive/')))
print(sum(sha256((p/r['原图']).read_bytes()).hexdigest() != r['原图 SHA-256'] for _,r in d.iterrows()))
print({a:len(list(p.glob(a+'/*.png')))+len(list(p.glob('deep-dive/'+a+'/*.png'))) for a in ['maoxiang','xingye']})
f = pd.read_csv(p/'deep-dive/flows.csv')
print(f.groupby('应用')['路径编号'].nunique(), f['路径编号'].nunique(),len(f),len(pd.read_csv(p/'deep-dive/comparisons.csv')))
print(set('deep-dive/'+v for v in f.PNG)-set(d['原图']))
for a, keys in [('parallel-odyssey-2.39.0',['getFriendCircleStatus','FriendCircleStatus','canInteract']),('xingye-2.65.213',['trigger_private_social_moment','exclusive_social_moment','npc_phone'])]:
    with ZipFile(f'references/{a}/apks/{a}.apk') as z:
        hits = {k:[] for k in keys}
        for n in z.namelist():
            if not n.endswith(('.dex','.js','app_settings.json','parallel_lynx_config.json')): continue
            b = z.read(n)
            for k in keys:
                if k.encode() in b: hits[k].append(n)
        for k,v in hits.items(): print(k,v[:2])
import csv
rows = list(csv.DictReader((p/'android-ui-v4-index.csv').open(encoding='utf-8-sig')))
files = {str(x.relative_to(p)) for g in ('maoxiang','xingye','deep-dive/maoxiang','deep-dive/xingye') for x in (p/g).glob('*.png')}
for x in files-{r['原图'] for r in rows}:
    print(x,[r['原图'] for r in rows if r['原图 SHA-256']==sha256((p/x).read_bytes()).hexdigest()])
from collections import Counter
print(Counter(x.split('/')[-2] for x in files if x in {r['原图'] for r in rows}))

```
