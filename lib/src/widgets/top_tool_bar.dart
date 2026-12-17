import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../screens/bilibili_video_page.dart';
import '../screens/magnet_config_page.dart';
import '../screens/search_page.dart';
import '../screens/settings_page.dart';

class TopToolBar extends StatefulWidget {
  const TopToolBar({super.key});
  @override
  State<TopToolBar> createState() => _TopToolBarState();
}

class _TopToolBarState extends State<TopToolBar> {
  final input = TextEditingController();
  bool bilibili = false;
  String? sourceUrl;
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  void search() {
    final query = input.text.trim();
    if (query.isEmpty && !bilibili) return;
    FocusScope.of(context).unfocus();
    final Widget page;
    if (bilibili ||
        RegExp(r'^BV[0-9A-Za-z]{10}$').hasMatch(query) ||
        query.startsWith('https://www.bilibili.com/video/')) {
      page = BilibiliVideoPage(initialKeyword: query);
    } else if (sourceUrl != null) {
      page = MagnetConfigPage(
        animeName: query,
        aliases: const [],
        initialSourceUrl: sourceUrl!,
        autoSearch: true,
      );
    } else {
      page = SearchPage(keyword: query);
    }
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final sources = settings.rssSources
        .where(
          (s) =>
              s['enabled'] != 'false' && (s['url'] ?? '').contains('{keyword}'),
        )
        .toList(growable: false);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: input,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => search(),
                  decoration: InputDecoration(
                    hintText: bilibili
                        ? '输入关键词或 BV 号'
                        : sourceUrl == null
                        ? '搜索番剧或书籍'
                        : '输入关键词搜索磁力资源',
                    suffixIcon: IconButton(
                      tooltip: '搜索',
                      onPressed: search,
                      icon: const Icon(Icons.search),
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: '设置',
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const SettingsPage()),
                ),
              ),
            ],
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('番剧资料'),
                  selected: !bilibili && sourceUrl == null,
                  onSelected: (_) => setState(() {
                    bilibili = false;
                    sourceUrl = null;
                  }),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('B站视频'),
                  selected: bilibili,
                  onSelected: (_) => setState(() {
                    bilibili = true;
                    sourceUrl = null;
                  }),
                ),
                for (final source in sources) ...[
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text(source['name'] ?? '资源源'),
                    selected: !bilibili && sourceUrl == source['url'],
                    onSelected: (_) => setState(() {
                      bilibili = false;
                      sourceUrl = source['url'];
                    }),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
