import 'dart:io';
import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/tng_theme.dart';
import '../widgets/liquid_glass.dart';
import 'account_manage_screen.dart';

class SettingsHubScreen extends StatelessWidget {
  final AppState state;
  const SettingsHubScreen({super.key, required this.state});

  void _openSubscriptionSheet(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => _SubscriptionScreen(state: state)),
    );
  }

  void _openPrivacySheet(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => _PrivacyScreen(state: state)),
    );
  }

  void _openRoutinesSheet(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => _RoutinesScreen(state: state)),
    );
  }

  void _openInstructionDialog(BuildContext context, Offset origin) {
    final ctrl = TextEditingController(text: state.customInstruction);
    showIosMorphDialog(
      context: context,
      origin: origin,
      builder: (ctx) {
        final p = TngPalette.of(ctx);
        return LiquidGlassBox(
          borderRadius: 28,
          padding: const EdgeInsets.all(22),
          child: SizedBox(
            width: 350,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Chỉ dẫn cá nhân hóa AI',
                  style: TextStyle(
                    color: p.textMain,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: ctrl,
                  maxLines: 4,
                  style: TextStyle(color: p.textMain, fontSize: 14.5),
                  decoration: InputDecoration(
                    hintText: 'VD: Trả lời ngắn gọn, giải thích dễ hiểu, ưu tiên ví dụ code...',
                    hintStyle: TextStyle(color: p.textSub),
                    filled: true,
                    fillColor: p.innerCard,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: p.glassBorder),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: Text('Hủy', style: TextStyle(color: p.textSub)),
                      ),
                    ),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: p.accent,
                          foregroundColor: p.isLight ? Colors.white : Colors.black,
                          shape: const StadiumBorder(),
                        ),
                        onPressed: () async {
                          await state.setCustomInstruction(ctrl.text.trim());
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                        child: const Text('Lưu bộ nhớ'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final p = TngPalette.of(context);
        return Scaffold(
          backgroundColor: p.bgBottom,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back_ios_new_rounded, color: p.accent),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              'Cài đặt & Trợ giúp',
              style: TextStyle(color: p.textMain, fontWeight: FontWeight.w600),
            ),
          ),
          body: Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.topCenter,
                radius: 1.25,
                colors: [p.bgTop, p.bgBottom],
              ),
            ),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                LiquidGlassBox(
                  borderRadius: 22,
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: Text('Giao diện Sáng (Light Mode)',
                            style: TextStyle(
                                color: p.textMain,
                                fontWeight: FontWeight.w500)),
                        subtitle: Text(
                          state.isLightMode
                              ? 'Đang bật nền kính sáng iOS 27'
                              : 'Đang bật nền kính tối Midnight',
                          style: TextStyle(color: p.textSub, fontSize: 12.5),
                        ),
                        value: state.isLightMode,
                        activeColor: p.accent,
                        onChanged: state.setLightMode,
                      ),
                      Divider(height: 1, color: p.divider),
                      _SetTile(
                        icon: Icons.workspace_premium_rounded,
                        title: 'Quản lý gói thuê bao',
                        badge: state.userTier,
                        onTap: (_) => _openSubscriptionSheet(context),
                      ),
                      Divider(height: 1, color: p.divider),
                      _SetTile(
                        icon: Icons.psychology_alt_rounded,
                        title: 'Trí thông minh cá nhân & Bộ nhớ',
                        onTap: (pos) => _openInstructionDialog(context, pos),
                      ),
                      Divider(height: 1, color: p.divider),
                      _SetTile(
                        icon: Icons.schedule_rounded,
                        title: 'Hành động đã lên lịch',
                        badge: state.routines.isEmpty
                            ? null
                            : '${state.routines.length}',
                        onTap: (_) => _openRoutinesSheet(context),
                      ),
                      Divider(height: 1, color: p.divider),
                      _SetTile(
                        icon: Icons.shield_outlined,
                        title: 'Quyền riêng tư',
                        onTap: (_) => _openPrivacySheet(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                LiquidGlassBox(
                  borderRadius: 22,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'TNG AI 1.0 — Flutter GPU Edition',
                        style: TextStyle(
                          color: p.textMain,
                          fontWeight: FontWeight.w700,
                          fontSize: 15.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Phiên bản 1.0.256 (Dart Native Impeller)\nPhát triển bởi Admin Trần Giàu.',
                        style: TextStyle(
                          color: p.textSub,
                          fontSize: 13.5,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SetTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? badge;
  final void Function(Offset pos) onTap;

  const _SetTile({
    required this.icon,
    required this.title,
    this.badge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = TngPalette.of(context);
    return SpringTap(
      pressedScale: 0.97,
      onTapWithOrigin: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        child: Row(
          children: [
            Icon(icon, color: p.accent, size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: p.textMain,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (badge != null)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: p.userBubble,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: p.userBubbleBorder),
                ),
                child: Text(
                  badge!,
                  style: TextStyle(
                    color: p.accent,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            const SizedBox(width: 6),
            Icon(Icons.chevron_right_rounded, color: p.textSub, size: 20),
          ],
        ),
      ),
    );
  }
}

class _SubscriptionScreen extends StatelessWidget {
  final AppState state;
  const _SubscriptionScreen({required this.state});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final p = TngPalette.of(context);
        const plans = [
          ('Basic', 'Miễn phí', 'Trò chuyện TNG AI Nhanh & Tư duy tiêu chuẩn'),
          ('Plus', '99.000đ/tháng', 'Tăng tốc phản hồi + mở rộng bộ nhớ cá nhân'),
          ('Pro', '199.000đ/tháng', 'Mở khóa TNG AI 1.0 Pro giải toán & code nâng cao'),
          ('Ultra', '499.000đ/tháng', 'Đặc quyền cao nhất TNG AI Ultra + Tạo ảnh ưu tiên'),
        ];
        return Scaffold(
          backgroundColor: p.bgBottom,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back_ios_new_rounded, color: p.accent),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text('Gói thuê bao',
                style: TextStyle(color: p.textMain, fontWeight: FontWeight.w600)),
          ),
          body: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: plans.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) {
              final (name, price, desc) = plans[i];
              final active = state.userTier == name;
              return LiquidGlassBox(
                borderRadius: 24,
                padding: const EdgeInsets.all(18),
                border: Border.all(
                  color: active ? p.accent : p.glassBorder,
                  width: active ? 1.8 : 1,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'TNG AI $name',
                          style: TextStyle(
                            color: p.textMain,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          price,
                          style: TextStyle(
                            color: p.accent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(desc, style: TextStyle(color: p.textSub, fontSize: 13.5)),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: SpringTap(
                        onTap: active ? null : () => state.setUserTier(name),
                        child: Container(
                          height: 42,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: active ? p.innerCard : p.userBubble,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                                color: active ? p.glassBorder : p.accent),
                          ),
                          child: Text(
                            active ? 'Đang sử dụng' : 'Kích hoạt $name',
                            style: TextStyle(
                              color: active ? p.textSub : p.accent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _PrivacyScreen extends StatelessWidget {
  final AppState state;
  const _PrivacyScreen({required this.state});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final p = TngPalette.of(context);
        const options = ['Luôn cho phép', 'Khi dùng ứng dụng', 'Hỏi mỗi lần', 'Từ chối'];
        return Scaffold(
          backgroundColor: p.bgBottom,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back_ios_new_rounded, color: p.accent),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text('Quyền riêng tư',
                style: TextStyle(color: p.textMain, fontWeight: FontWeight.w600)),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              LiquidGlassBox(
                borderRadius: 22,
                child: Column(
                  children: state.privacyPerms.entries.map((entry) {
                    return ListTile(
                      title: Text(entry.key,
                          style: TextStyle(
                              color: p.textMain, fontWeight: FontWeight.w500)),
                      trailing: DropdownButton<String>(
                        value: entry.value,
                        dropdownColor: p.surface,
                        underline: const SizedBox.shrink(),
                        style: TextStyle(color: p.accent, fontSize: 13.5),
                        items: options
                            .map((o) =>
                                DropdownMenuItem(value: o, child: Text(o)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) state.setPrivacyPerm(entry.key, v);
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RoutinesScreen extends StatelessWidget {
  final AppState state;
  const _RoutinesScreen({required this.state});

  void _openAdd(BuildContext context, Offset origin) {
    final nameCtrl = TextEditingController();
    final timeCtrl = TextEditingController(text: '07:00');
    String repeat = 'Hàng ngày';
    showIosMorphDialog(
      context: context,
      origin: origin,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) {
          final p = TngPalette.of(ctx);
          return LiquidGlassBox(
            borderRadius: 28,
            padding: const EdgeInsets.all(22),
            child: SizedBox(
              width: 340,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Thêm hành động mới',
                      style: TextStyle(
                          color: p.textMain,
                          fontSize: 18,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 14),
                  TextField(
                    controller: nameCtrl,
                    style: TextStyle(color: p.textMain),
                    decoration: InputDecoration(
                      hintText: 'VD: Tóm tắt tin tức buổi sáng',
                      hintStyle: TextStyle(color: p.textSub),
                      filled: true,
                      fillColor: p.innerCard,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: p.glassBorder),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: timeCtrl,
                          style: TextStyle(color: p.textMain),
                          decoration: InputDecoration(
                            hintText: '07:00',
                            filled: true,
                            fillColor: p.innerCard,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: p.glassBorder),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      DropdownButton<String>(
                        value: repeat,
                        dropdownColor: p.surface,
                        style: TextStyle(color: p.accent),
                        items: const ['Một lần', 'Hàng ngày', 'Hàng tuần', 'Hàng tháng']
                            .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setLocal(() => repeat = v);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: Text('Hủy', style: TextStyle(color: p.textSub)),
                        ),
                      ),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: p.accent,
                            foregroundColor:
                                p.isLight ? Colors.white : Colors.black,
                            shape: const StadiumBorder(),
                          ),
                          onPressed: () async {
                            if (nameCtrl.text.trim().isNotEmpty) {
                              await state.addRoutine(
                                  nameCtrl.text, repeat, timeCtrl.text.trim());
                            }
                            if (ctx.mounted) Navigator.pop(ctx);
                          },
                          child: const Text('Lưu lịch'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final p = TngPalette.of(context);
        return Scaffold(
          backgroundColor: p.bgBottom,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back_ios_new_rounded, color: p.accent),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text('Hành động đã lên lịch',
                style: TextStyle(color: p.textMain, fontWeight: FontWeight.w600)),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: SpringTap(
                  onTapWithOrigin: (pos) => _openAdd(context, pos),
                  child: Icon(Icons.add_circle_outline_rounded, color: p.accent),
                ),
              ),
            ],
          ),
          body: state.routines.isEmpty
              ? Center(
                  child: Text('Chưa có lịch tự động nào',
                      style: TextStyle(color: p.textSub)),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.routines.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final r = state.routines[i];
                    return LiquidGlassBox(
                      borderRadius: 20,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(r.name,
                                    style: TextStyle(
                                        color: p.textMain,
                                        fontWeight: FontWeight.w600)),
                                Text('${r.repeat} • ${r.timeStr}',
                                    style: TextStyle(
                                        color: p.textSub, fontSize: 12.5)),
                              ],
                            ),
                          ),
                          Switch(
                            value: r.enabled,
                            activeColor: p.accent,
                            onChanged: (_) => state.toggleRoutine(r.id),
                          ),
                          IconButton(
                            icon: Icon(Icons.delete_outline_rounded,
                                color: p.danger, size: 20),
                            onPressed: () => state.deleteRoutine(r.id),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}

void showAccountQuickModal(
  BuildContext context,
  AppState state,
  Offset origin,
) {
  showIosMorphDialog(
    context: context,
    origin: origin,
    builder: (ctx) => AnimatedBuilder(
      animation: state,
      builder: (ctx, _) {
        final p = TngPalette.of(ctx);
        final acc = state.activeAccount;
        final initial = acc.name.isNotEmpty ? acc.name[0].toUpperCase() : 'K';

        return LiquidGlassBox(
          borderRadius: 28,
          padding: const EdgeInsets.all(20),
          child: SizedBox(
            width: 350,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  acc.email,
                  style: TextStyle(
                    color: p.textSub,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(acc.colorValue),
                    image: acc.avatarPath != null &&
                            File(acc.avatarPath!).existsSync()
                        ? DecorationImage(
                            image: FileImage(File(acc.avatarPath!)),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: acc.avatarPath == null
                      ? Text(
                          initial,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                          ),
                        )
                      : null,
                ),
                const SizedBox(height: 10),
                Text(
                  'Chào ${acc.name}!',
                  style: TextStyle(
                    color: p.textMain,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'ID: ${acc.id} • Gói ${state.userTier}',
                  style: TextStyle(color: p.textSub, fontSize: 12.5),
                ),
                const SizedBox(height: 14),
                SpringTap(
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AccountManageScreen(state: state),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: p.accent),
                      color: p.userBubble,
                    ),
                    child: Text(
                      'Quản lý tài khoản TNG AI',
                      style: TextStyle(
                        color: p.accent,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Divider(color: p.divider, height: 1),
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 160),
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (final a in state.accounts)
                        ListTile(
                          dense: true,
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 6),
                          leading: CircleAvatar(
                            radius: 16,
                            backgroundColor: Color(a.colorValue),
                            child: Text(
                              a.name.isNotEmpty ? a.name[0].toUpperCase() : 'K',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          title: Text(a.name,
                              style: TextStyle(
                                  color: p.textMain,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14)),
                          subtitle: Text(a.email,
                              style:
                                  TextStyle(color: p.textSub, fontSize: 12)),
                          trailing: a.active
                              ? Icon(Icons.check_circle_rounded,
                                  color: p.accent, size: 18)
                              : IconButton(
                                  icon: Icon(Icons.delete_outline,
                                      color: p.danger, size: 18),
                                  onPressed: () => state.deleteAccount(a.id),
                                ),
                          onTap: () {
                            if (!a.active) state.switchAccount(a.id);
                          },
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                SpringTap(
                  onTapWithOrigin: (pos) {
                    final nCtrl = TextEditingController();
                    final eCtrl = TextEditingController();
                    showIosMorphDialog(
                      context: ctx,
                      origin: pos,
                      builder: (addCtx) {
                        final p2 = TngPalette.of(addCtx);
                        return LiquidGlassBox(
                          borderRadius: 26,
                          padding: const EdgeInsets.all(22),
                          child: SizedBox(
                            width: 320,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('Thêm tài khoản mới',
                                    style: TextStyle(
                                        color: p2.textMain,
                                        fontSize: 17,
                                        fontWeight: FontWeight.w600)),
                                const SizedBox(height: 12),
                                TextField(
                                  controller: nCtrl,
                                  style: TextStyle(color: p2.textMain),
                                  decoration: InputDecoration(
                                    hintText: 'Tên hiển thị',
                                    hintStyle: TextStyle(color: p2.textSub),
                                    filled: true,
                                    fillColor: p2.innerCard,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                TextField(
                                  controller: eCtrl,
                                  style: TextStyle(color: p2.textMain),
                                  decoration: InputDecoration(
                                    hintText: 'Email (tuỳ chọn)',
                                    hintStyle: TextStyle(color: p2.textSub),
                                    filled: true,
                                    fillColor: p2.innerCard,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextButton(
                                        onPressed: () => Navigator.pop(addCtx),
                                        child: Text('Hủy',
                                            style:
                                                TextStyle(color: p2.textSub)),
                                      ),
                                    ),
                                    Expanded(
                                      child: ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: p2.accent,
                                          foregroundColor: p2.isLight
                                              ? Colors.white
                                              : Colors.black,
                                          shape: const StadiumBorder(),
                                        ),
                                        onPressed: () async {
                                          await state.addAccount(
                                              nCtrl.text, eCtrl.text);
                                          if (addCtx.mounted) {
                                            Navigator.pop(addCtx);
                                          }
                                        },
                                        child: const Text('Thêm'),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: p.innerCard,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      '+ Thêm tài khoản khác',
                      style: TextStyle(
                        color: p.textMain,
                        fontWeight: FontWeight.w600,
                        fontSize: 13.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
