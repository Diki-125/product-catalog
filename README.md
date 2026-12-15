# 产品手册（模块化模板）

内容和排版分开管理：**每个产品一个文件，增加、删减或淘汰产品都不用动排版。**
目录页码、分类扉页、页眉都会自动更新。

## 文件结构

```
product-catalog/
├── catalog.yaml          这一期收录哪些产品、怎么分类、什么顺序（目录清单）
├── products/             产品资料，一个产品一个文件
│   ├── _template.yaml    新产品模板（以 _ 开头的文件不会被收录）
│   ├── ax-200.yaml
│   └── ...
├── images/               产品图片
├── theme.typ             品牌设定：颜色、字体、字号
├── components/           版式模块（改一个模块，全册对应页面一起变）
│   ├── cover.typ         封面、封底
│   ├── contents.typ      产品总览（兼目录，页码自动生成）
│   ├── category-page.typ 分类扉页
│   ├── product-page.typ  产品页
│   ├── spec-table.typ    技术参数表
│   └── page-frame.typ    页眉、页脚、审核版水印
├── catalog.typ           主文件：把模块拼起来（平时不用改）
└── build.sh              检查并生成 PDF
```

## 日常操作

| 要做的事 | 怎么做 |
|---|---|
| 新增产品 | 复制 `products/_template.yaml`，改名为产品编号（如 `ax-600.yaml`），填写内容；再在 `catalog.yaml` 对应分类下加一行 `- ax-600` |
| 新产品资料待确认 | 产品文件里写 `status: draft`，它只出现在审核版里 |
| 这一期暂不收录 | 在 `catalog.yaml` 那一行前面加 `#` |
| 淘汰产品 | 产品文件里改成 `status: retired`。文件保留，历史可查，手册里自动不再出现 |
| 调整顺序 | 在 `catalog.yaml` 里上下移动那一行 |
| 新增分类 | 在 `catalog.yaml` 的 `categories` 下加一段 |
| 改参数、文案 | 只改对应的产品文件 |
| 换颜色、字体 | 只改 `theme.typ` |
| 改产品页版式 | 只改 `components/product-page.typ`，所有产品页一起变 |

产品编号（文件名）只用小写字母、数字和连字符，例如 `ax-200`。

## 生成 PDF

先安装一次 Typst：`brew install typst`

```bash
./build.sh            # 正式版 → output/catalog.pdf
./build.sh review     # 审核版 → output/catalog-review.pdf
```

审核版会多显示 `draft` 产品（带红色标记），每页有 REVIEW COPY 水印，目录页还会列出被跳过的产品。适合发给工程师核对技术参数，也不会被误当成正式版发给客户。

## 自动检查

生成前会自动检查以下问题，有错误就不生成 PDF：

- `catalog.yaml` 里写了某个产品，但找不到它的文件
- 同一个产品在清单里出现两次
- `status` 写错（只能是 active / draft / retired）
- 缺少必填项：型号 `model`、名称 `name`、参数 `specs`

以下情况会给出提醒：

- 有产品文件，但没收录进 `catalog.yaml`（可能忘了加）
- 已淘汰的产品还留在清单里（会被自动跳过）

另外，如果某个分类下的产品全部淘汰了，这个分类会整类自动消失。

## 用 Git 管理版本

```bash
git init
git add .
git commit -m "初始版本"
```

之后的习惯：

- **一次改动，一次 commit**，说明写清楚，比如 `git commit -m "AX-300 行程改为 450 mm"`
- **每次发给客户的版本都打 tag**，比如 `git tag 2027-v1`
- **试新版式就开分支**，比如 `git switch -c 新封面`，满意再合并回来
- `output/` 不进 Git。任何历史版本都可以重新生成：`git checkout 2027-v1 && ./build.sh`
- 查看两个版本之间改了什么：`git diff 2027-v1 2027-v2 -- products/`
- 图片多了以后，建议用 Git LFS 管理 `images/`

## 编辑器

推荐 VS Code，加装 **Tinymist** 插件。打开 `catalog.typ` 就能边改边实时预览（预览显示的是正式版）。
