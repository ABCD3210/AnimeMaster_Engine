import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import '../models/rss_resource.dart';

class ResourceCatalog {
  final int revision;
  final List<Map<String, String>> sources;
  const ResourceCatalog(this.revision, this.sources);
  static const bundled = ResourceCatalog(1, [
    {
      'id': 'dmhy',
      'name': '动漫花园 (DMHY)',
      'url': 'https://share.dmhy.org/topics/rss/rss.xml?keyword={keyword}',
    },
    {
      'id': 'mikan',
      'name': '蜜柑计划 (Mikan)',
      'url': 'https://mikanani.me/RSS/Search?searchstr={keyword}',
    },
    {
      'id': 'nyaa',
      'name': 'Nyaa 动画',
      'url': 'https://nyaa.si/?page=rss&c=1_0&q={keyword}',
    },
  ]);

  /// 本地内置源：不依赖远程签名目录，断网或目录签名更新失败时也可用。
  /// 全部为按关键词搜索的 RSS 地址，`{keyword}` 会被替换为 URL 编码后的关键词。
  static const bundledExtras = <Map<String, String>>[
    {
      'id': 'mikan_tv',
      'name': '蜜柑计划 (直连镜像)',
      'url': 'https://mikanime.tv/RSS/Search?searchstr={keyword}',
    },
    {
      'id': 'mikan_tangbai',
      'name': '蜜柑计划 (备用镜像)',
      'url': 'https://mikan.tangbai.cc/RSS/Search?searchstr={keyword}',
    },
    {
      'id': 'acgnx_cc',
      'name': '末日动漫资源库',
      'url': 'https://share.acgnx.cc/rss.xml?keyword={keyword}',
    },
    {
      'id': 'acgnx_se',
      'name': '末日动漫资源库 (备用)',
      'url': 'https://share.acgnx.se/rss.xml?keyword={keyword}',
    },
    {
      'id': 'acgnx_anime',
      'name': '末日动漫·动画分类',
      'url': 'https://share.acgnx.cc/rss-sort-1.xml?keyword={keyword}',
    },
    {
      'id': 'animegarden',
      'name': 'AnimeGarden 聚合',
      'url':
          'https://api.animes.garden/feed.xml?include={keyword}&type=%E5%8A%A8%E7%94%BB',
    },
    {
      'id': 'animegarden_all',
      'name': 'AnimeGarden 全类型',
      'url': 'https://api.animes.garden/feed.xml?include={keyword}',
    },
    {
      'id': 'comicat',
      'name': '漫猫动漫 (Comicat)',
      'url': 'https://www.comicat.org/rss.xml?keyword={keyword}',
    },
    {
      'id': 'acgrip',
      'name': 'ACG.RIP',
      'url': 'https://acg.rip/.xml?term={keyword}',
    },
    {
      'id': 'dmhy_mirror',
      'name': '动漫花园 (镜像)',
      'url': 'https://dmhy.anoneko.com/topics/rss/rss.xml?keyword={keyword}',
    },
    {
      'id': 'tokyotosho',
      'name': 'TokyoTosho',
      'url': 'https://www.tokyotosho.info/rss.php?filter=0&terms={keyword}',
    },
    {
      'id': 'nyaa_all',
      'name': 'Nyaa 全部分类',
      'url': 'https://nyaa.si/?page=rss&c=0_0&q={keyword}',
    },
    {
      'id': 'nyaa_live',
      'name': 'Nyaa 真人影视',
      'url': 'https://nyaa.si/?page=rss&c=4_0&q={keyword}',
    },
    {
      'id': 'nyaa_music',
      'name': 'Nyaa 音乐',
      'url': 'https://nyaa.si/?page=rss&c=2_0&q={keyword}',
    },
    {
      'id': 'nyaa_lit',
      'name': 'Nyaa 文档',
      'url': 'https://nyaa.si/?page=rss&c=3_0&q={keyword}',
    },
    {
      'id': 'nyaa_software',
      'name': 'Nyaa 软件',
      'url': 'https://nyaa.si/?page=rss&c=6_0&q={keyword}',
    },
    {
      'id': 'nyaa_trusted',
      'name': 'Nyaa 动画·可信组',
      'url': 'https://nyaa.si/?page=rss&c=1_0&f=1&q={keyword}',
    },
    {
      'id': 'nyaa_batch',
      'name': 'Nyaa 动画·合集',
      'url': 'https://nyaa.si/?page=rss&c=1_0&f=2&q={keyword}',
    },
    {
      'id': 'nyaa_land',
      'name': 'Nyaa (国内镜像)',
      'url': 'https://nyaa.land/?page=rss&c=1_0&q={keyword}',
    },
    {
      'id': 'sukebei',
      'name': 'Sukebei (18+)',
      'url': 'https://sukebei.nyaa.si/?page=rss&c=0_0&q={keyword}',
    },
    {
      'id': 'eztv',
      'name': 'EZTV 美剧',
      'url': 'https://eztvx.to/ezrss.xml?search={keyword}',
    },
    {'id': 'yts', 'name': 'YTS 电影', 'url': 'https://yts.pw/rss?q={keyword}'},
    {
      'id': 'nyaa_en',
      'name': 'Nyaa 动画·英文字幕',
      'url': 'https://nyaa.si/?page=rss&c=1_1&q={keyword}',
    },
    {
      'id': 'nyaa_zh',
      'name': 'Nyaa 动画·非英文字幕',
      'url': 'https://nyaa.si/?page=rss&c=1_2&q={keyword}',
    },
    {
      'id': 'nyaa_raw',
      'name': 'Nyaa 动画·生肉',
      'url': 'https://nyaa.si/?page=rss&c=1_3&q={keyword}',
    },
    {
      'id': 'nyaa_land_all',
      'name': 'Nyaa (国内镜像·全部)',
      'url': 'https://nyaa.land/?page=rss&c=0_0&q={keyword}',
    },
    {
      'id': 'tpb',
      'name': 'The Pirate Bay',
      'url': 'https://apibay.org/q.php?q={keyword}',
    },
    {
      'id': 'torrents_csv',
      'name': 'Torrents-CSV 全网索引',
      'url': 'https://torrents-csv.com/service/search?q={keyword}&size=100',
    },
    {
      'id': 'tpb_ebooks',
      'name': 'TPB 电子书',
      'url': 'https://apibay.org/q.php?q={keyword}&cat=601',
    },
    {
      'id': 'tpb_comics',
      'name': 'TPB 漫画',
      'url': 'https://apibay.org/q.php?q={keyword}&cat=602',
    },
    {
      'id': 'tpb_magazines',
      'name': 'TPB 杂志',
      'url': 'https://apibay.org/q.php?q={keyword}&cat=603',
    },
    {
      'id': 'tpb_audiobooks',
      'name': 'TPB 有声书',
      'url': 'https://apibay.org/q.php?q={keyword}&cat=102',
    },
    {
      'id': 'nyaa_books',
      'name': 'Nyaa 文学·全部',
      'url': 'https://nyaa.si/?page=rss&c=3_0&q={keyword}',
    },
    {
      'id': 'nyaa_books_en',
      'name': 'Nyaa 文学·英译',
      'url': 'https://nyaa.si/?page=rss&c=3_1&q={keyword}',
    },
    {
      'id': 'nyaa_books_non_en',
      'name': 'Nyaa 文学·非英译',
      'url': 'https://nyaa.si/?page=rss&c=3_2&q={keyword}',
    },
    {
      'id': 'nyaa_books_raw',
      'name': 'Nyaa 文学·生肉',
      'url': 'https://nyaa.si/?page=rss&c=3_3&q={keyword}',
    },
    {
      'id': 'nyaa_audio_lossless',
      'name': 'Nyaa 音频·无损',
      'url': 'https://nyaa.si/?page=rss&c=2_1&q={keyword}',
    },
    {
      'id': 'nyaa_audio_lossy',
      'name': 'Nyaa 音频·有损',
      'url': 'https://nyaa.si/?page=rss&c=2_2&q={keyword}',
    },
    {
      'id': 'fitgirl',
      'name': 'FitGirl Repacks',
      'url': 'https://fitgirl-repacks.site/?s={keyword}&feed=rss2',
    },
    {
      'id': 'cilimao',
      'name': '磁力猫/磁力狗 搜索',
      'url': 'https://aries.blcilixingtz.com/api/v1/search?keyword={keyword}',
    },
    {
      'id': 'cilimao2',
      'name': '磁力猫/磁力狗 搜索 (备用)',
      'url': 'https://pink.blcilixingtz.com/api/v1/search?keyword={keyword}',
    },
  ];

  /// 首次启动默认启用的全部内置搜索源（签名目录 + 本地扩展）。
  static List<Map<String, String>> get bundledDefaults => [
    ...bundled.sources,
    ...bundledExtras,
  ];

  /// 内置订阅更新源：没有关键词的固定 RSS，用于“收藏 → 订阅更新”自动追新。
  static const bundledSubscriptions = <Map<String, String>>[
    {
      'id': 'sub_dmhy',
      'name': '动漫花园 (DMHY)',
      'url': 'https://share.dmhy.org/topics/rss/rss.xml',
    },
    {
      'id': 'sub_mikan',
      'name': '蜜柑计划 (Mikan)',
      'url': 'https://mikanime.tv/RSS/Classic',
    },
    {
      'id': 'sub_mikan_tangbai',
      'name': '蜜柑计划 (备用镜像)',
      'url': 'https://mikan.tangbai.cc/RSS/Classic',
    },
    {
      'id': 'sub_acgnx',
      'name': '末日动漫资源库',
      'url': 'https://share.acgnx.cc/rss.xml',
    },
    {
      'id': 'sub_animegarden',
      'name': 'AnimeGarden 聚合',
      'url': 'https://api.animes.garden/feed.xml',
    },
    {
      'id': 'sub_comicat',
      'name': '漫猫动漫 (Comicat)',
      'url': 'https://www.comicat.org/rss.xml',
    },
    {'id': 'sub_acgrip', 'name': 'ACG.RIP', 'url': 'https://acg.rip/.xml'},
    {
      'id': 'sub_dmhy_mirror',
      'name': '动漫花园 (镜像)',
      'url': 'https://dmhy.anoneko.com/topics/rss/rss.xml',
    },
    {
      'id': 'sub_tokyotosho',
      'name': 'TokyoTosho',
      'url': 'https://www.tokyotosho.info/rss.php',
    },
    {
      'id': 'sub_nyaa_anime',
      'name': 'Nyaa 动画',
      'url': 'https://nyaa.si/?page=rss&c=1_0',
    },
    {
      'id': 'sub_nyaa_all',
      'name': 'Nyaa 全部分类',
      'url': 'https://nyaa.si/?page=rss&c=0_0',
    },
    {
      'id': 'sub_nyaa_live',
      'name': 'Nyaa 真人影视',
      'url': 'https://nyaa.si/?page=rss&c=4_0',
    },
    {
      'id': 'sub_nyaa_music',
      'name': 'Nyaa 音乐',
      'url': 'https://nyaa.si/?page=rss&c=2_0',
    },
    {
      'id': 'sub_nyaa_lit',
      'name': 'Nyaa 文档',
      'url': 'https://nyaa.si/?page=rss&c=3_0',
    },
    {
      'id': 'sub_nyaa_software',
      'name': 'Nyaa 软件',
      'url': 'https://nyaa.si/?page=rss&c=6_0',
    },
    {
      'id': 'sub_nyaa_land',
      'name': 'Nyaa (国内镜像)',
      'url': 'https://nyaa.land/?page=rss&c=1_0',
    },
    {
      'id': 'sub_sukebei',
      'name': 'Sukebei (18+)',
      'url': 'https://sukebei.nyaa.si/?page=rss',
    },
    {'id': 'sub_eztv', 'name': 'EZTV 美剧', 'url': 'https://eztvx.to/ezrss.xml'},
    {'id': 'sub_yts', 'name': 'YTS 电影', 'url': 'https://yts.pw/rss'},
    {
      'id': 'sub_tpb_ebooks',
      'name': 'TPB 电子书',
      'url': 'https://apibay.org/q.php?q=*&cat=601',
    },
    {
      'id': 'sub_tpb_comics',
      'name': 'TPB 漫画',
      'url': 'https://apibay.org/q.php?q=*&cat=602',
    },
    {
      'id': 'sub_tpb_magazines',
      'name': 'TPB 杂志',
      'url': 'https://apibay.org/q.php?q=*&cat=603',
    },
    {
      'id': 'sub_tpb_audiobooks',
      'name': 'TPB 有声书',
      'url': 'https://apibay.org/q.php?q=*&cat=102',
    },
    {
      'id': 'sub_nyaa_books',
      'name': 'Nyaa 文学·全部',
      'url': 'https://nyaa.si/?page=rss&c=3_0',
    },
    {
      'id': 'sub_nyaa_books_en',
      'name': 'Nyaa 文学·英译',
      'url': 'https://nyaa.si/?page=rss&c=3_1',
    },
    {
      'id': 'sub_nyaa_books_non_en',
      'name': 'Nyaa 文学·非英译',
      'url': 'https://nyaa.si/?page=rss&c=3_2',
    },
    {
      'id': 'sub_nyaa_books_raw',
      'name': 'Nyaa 文学·生肉',
      'url': 'https://nyaa.si/?page=rss&c=3_3',
    },
    {
      'id': 'sub_nyaa_audio_lossless',
      'name': 'Nyaa 音频·无损',
      'url': 'https://nyaa.si/?page=rss&c=2_1',
    },
    {
      'id': 'sub_nyaa_audio_lossy',
      'name': 'Nyaa 音频·有损',
      'url': 'https://nyaa.si/?page=rss&c=2_2',
    },
    {
      'id': 'sub_fitgirl',
      'name': 'FitGirl Repacks',
      'url': 'https://fitgirl-repacks.site/feed/',
    },
    {
      'id': 'sub_linuxtracker',
      'name': 'LinuxTracker',
      'url': 'https://linuxtracker.org/rss.php',
    },
  ];

  /// 内置源合并版本：每次新增内置源时递增，触发旧安装的一次性补齐。
  static const int localRevision = 5;

  static bool isBuiltinUrl(String url) =>
      bundled.sources.any((s) => s['url'] == url) ||
      bundledExtras.any((s) => s['url'] == url);
  static const url =
      'https://raw.githubusercontent.com/CongutSun/AnimeMaster_Engine/main/tools/resource_catalog/signed.json';

  /// 内置 GitHub 镜像，按顺序尝试；任一镜像失效时自动切换下一个。
  static const mirrorUrls = <String>[
    'https://gh-proxy.com/https://raw.githubusercontent.com/CongutSun/AnimeMaster_Engine/main/tools/resource_catalog/signed.json',
    'https://cdn.jsdelivr.net/gh/CongutSun/AnimeMaster_Engine@main/tools/resource_catalog/signed.json',
    'https://fastly.jsdelivr.net/gh/CongutSun/AnimeMaster_Engine@main/tools/resource_catalog/signed.json',
    'https://gcore.jsdelivr.net/gh/CongutSun/AnimeMaster_Engine@main/tools/resource_catalog/signed.json',
    'https://ghproxy.net/https://raw.githubusercontent.com/CongutSun/AnimeMaster_Engine/main/tools/resource_catalog/signed.json',
    'https://ghfast.top/https://raw.githubusercontent.com/CongutSun/AnimeMaster_Engine/main/tools/resource_catalog/signed.json',
  ];
  static const _modulus =
      'c1f5053063658b0dff101cebe089bf02cadd611a1a3ef4eafb814dd9c354de527723bd6de559e75ca56affef7831ddfe91fa39484377118976056c28408145b0a7310f30432e9d178af99ed96ec6ea0a0caee8fbea23894a6f7ea61e01f5360b8d55277d3fd3dfac575c40cb3124d756057377b2891eaff5083cbbb6d95cffaa11a0ee015ed445e38b2fda58bd3b21160f9490eb7d550e4a6d6b338ebbcb3fcc71281a994926a7d49a126e6502a747bdc63b44056ee7dc98095f5fe96f7a0a645ac57137096d6ccb05869a22151a20e7e361f9d2ceec55cdbb9d1822881fbf1f3cd7c30fafc220da483947d013e88d5ccdce5e996987bab12127ca8e2c349e95';

  static ResourceCatalog verify(String envelope) {
    if (envelope.length > 64000) throw const FormatException('目录过大');
    final doc = jsonDecode(envelope) as Map;
    final bytes = base64Decode(doc['payload'] as String);
    final signature = base64Decode(doc['signature'] as String);
    String hex(List<int> values) =>
        values.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    if (signature.length != 256) throw const FormatException('目录签名无效');
    final value = BigInt.parse(hex(signature), radix: 16);
    final modulus = BigInt.parse(_modulus, radix: 16);
    const sha256Prefix = '3031300d060960864801650304020105000420';
    final digest = sha256Prefix + sha256.convert(bytes).toString();
    final expected = '0001${'ff' * ((512 - 6 - digest.length) ~/ 2)}00$digest';
    if (value >= modulus ||
        value
                .modPow(BigInt.from(65537), modulus)
                .toRadixString(16)
                .padLeft(512, '0') !=
            expected) {
      throw const FormatException('目录签名无效');
    }
    final data = jsonDecode(utf8.decode(bytes)) as Map;
    final entries = <Map<String, String>>[];
    final ids = <String>{};
    for (final s in data['sources'] as List) {
      final id = s['id'] as String,
          name = s['name'] as String,
          url = s['url'] as String;
      if (!ids.add(id) ||
          id.isEmpty ||
          name.isEmpty ||
          validateRssUrl(url, search: true) != null) {
        throw const FormatException('目录来源无效');
      }
      entries.add({'id': id, 'name': name, 'url': url});
    }
    return ResourceCatalog(data['revision'] as int, entries);
  }

  static Future<String> fetch() async {
    Object? lastError;
    for (final candidate in [...mirrorUrls, url]) {
      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 4),
          receiveTimeout: const Duration(seconds: 6),
        ),
      );
      try {
        final response = await dio.get<ResponseBody>(
          candidate,
          options: Options(
            responseType: ResponseType.stream,
            followRedirects: false,
          ),
        );
        final bytes = <int>[];
        await for (final chunk in response.data!.stream) {
          if (bytes.length + chunk.length > 64000) {
            throw const FormatException('目录过大');
          }
          bytes.addAll(chunk);
        }
        final envelope = utf8.decode(bytes);
        verify(envelope);
        return envelope;
      } catch (error) {
        lastError = error;
      } finally {
        dio.close(force: true);
      }
    }
    throw lastError ?? const FormatException('来源目录暂不可用');
  }
}
