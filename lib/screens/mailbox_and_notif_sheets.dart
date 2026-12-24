import 'package:flutter/material.dart';
import '../models/tng_models.dart';
import '../state/app_state.dart';
import '../theme/tng_theme.dart';
import '../widgets/liquid_glass.dart';

class MailboxScreen extends StatefulWidget {
  final AppState state;
  const MailboxScreen({super.key, required this.state});

  @override
  State<MailboxScreen> createState() => _MailboxScreenState();
}

class _MailboxScreenState extends State<MailboxScreen> {
  bool selectMode = false;
  final Set<String> selected = {};

  void _openLetter(MailLetter letter, Offset origin) {
    widget.state.markMailRead(letter.id);
    showIosMorphDialog(
      context: context,
      origin: origin,
      builder: (ctx) => ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Container(
          width: 360,
          constraints: const BoxConstraints(maxHeight: 540),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(letter.colorStart), Color(letter.colorEnd)],
            ),
            border: Border.all(color: const Color(0x44FFFFFF), width: 1.2),
            borderRadius: BorderRadius.circular(30),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: const Color(0x30FFFFFF),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    alignment: Alignment.center,
                    child: Text(letter.icon, style: const TextStyle(fontSize: 28)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          letter.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          letter.timeLabel,
                          style: const TextStyle(
                            color: Color(0xCCFFFFFF),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Divider(color: Color(0x40FFFFFF)),
              ),
              Flexible(
                child: SingleChildScrollView(
                  child: Text(
                    letter.body,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      height: 1.65,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  letter.footer,
                  style: const TextStyle(
                    color: Color(0xE6FFFFFF),
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: SpringTap(
                  onTap: () => Navigator.pop(ctx),
                  child: Container(
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0x36FFFFFF),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'Đóng thư',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final p = TngPalette.of(context);
        final list = widget.state.letters;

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
              selectMode ? 'Đã chọn ${selected.length}' : 'Hòm thư TNG AI',
              style: TextStyle(color: p.textMain, fontWeight: FontWeight.w600),
            ),
            actions: [
              if (list.isNotEmpty)
                TextButton(
                  onPressed: () => setState(() {
                    selectMode = !selectMode;
                    selected.clear();
                  }),
                  child: Text(
                    selectMode ? 'Xong' : 'Chọn',
                    style: TextStyle(color: p.accent, fontWeight: FontWeight.w600),
                  ),
                ),
              if (selectMode && selected.isNotEmpty)
                IconButton(
                  icon: Icon(Icons.delete_rounded, color: p.danger),
                  onPressed: () async {
                    await widget.state.deleteMails({...selected});
                    setState(() {
                      selected.clear();
                      selectMode = false;
                    });
                  },
                ),
            ],
          ),
          body: Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.topCenter,
                radius: 1.2,
                colors: [p.bgTop, p.bgBottom],
              ),
            ),
            child: list.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.mark_email_read_outlined,
                            size: 64, color: p.textSub),
                        const SizedBox(height: 14),
                        Text(
                          'Hòm thư đang trống',
                          style: TextStyle(
                            color: p.textMain,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) {
                      final m = list[i];
                      final isSel = selected.contains(m.id);
                      return Dismissible(
                        key: ValueKey(m.id),
                        direction: DismissDirection.endToStart,
                        onDismissed: (_) => widget.state.deleteMails({m.id}),
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 22),
                          decoration: BoxDecoration(
                            color: p.danger,
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: const Icon(Icons.delete_rounded,
                              color: Colors.white),
                        ),
                        child: SpringTap(
                          onTapWithOrigin: (pos) {
                            if (selectMode) {
                              setState(() {
                                if (isSel) {
                                  selected.remove(m.id);
                                } else {
                                  selected.add(m.id);
                                }
                              });
                            } else {
                              _openLetter(m, pos);
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Color(m.colorStart).withAlpha(210),
                                  Color(m.colorEnd).withAlpha(195),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: isSel
                                    ? Colors.white
                                    : const Color(0x40FFFFFF),
                                width: isSel ? 2 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                if (selectMode)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 12),
                                    child: Icon(
                                      isSel
                                          ? Icons.check_circle_rounded
                                          : Icons.radio_button_unchecked,
                                      color: Colors.white,
                                    ),
                                  ),
                                Container(
                                  width: 46,
                                  height: 46,
                                  decoration: BoxDecoration(
                                    color: const Color(0x2EFFFFFF),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(m.icon,
                                      style: const TextStyle(fontSize: 22)),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        m.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        m.timeLabel,
                                        style: const TextStyle(
                                          color: Color(0xD0FFFFFF),
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (!m.isRead)
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Color(0xFFFF3B30),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        );
      },
    );
  }
}

void showNotificationsModal(BuildContext context, AppState state, Offset origin) {
  showIosMorphDialog(
    context: context,
    origin: origin,
    builder: (ctx) => AnimatedBuilder(
      animation: state,
      builder: (ctx, _) {
        final p = TngPalette.of(ctx);
        final list = state.notifications;
        return LiquidGlassBox(
          borderRadius: 28,
          padding: const EdgeInsets.all(18),
          child: SizedBox(
            width: 370,
            height: 460,
            child: Column(
              children: [
                Row(
                  children: [
                    Text(
                      'Thông báo',
                      style: TextStyle(
                        color: p.textMain,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    if (state.unreadNotifCount > 0)
                      TextButton(
                        onPressed: state.markAllNotifsRead,
                        child: Text(
                          'Đã đọc hết',
                          style: TextStyle(color: p.accent, fontSize: 13),
                        ),
                      ),
                    IconButton(
                      icon: Icon(Icons.close_rounded, color: p.textSub),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                Divider(height: 1, color: p.divider),
                const SizedBox(height: 10),
                Expanded(
                  child: list.isEmpty
                      ? Center(
                          child: Text(
                            'Chưa có thông báo mới',
                            style: TextStyle(color: p.textSub),
                          ),
                        )
                      : ListView.separated(
                          itemCount: list.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                          itemBuilder: (_, i) {
                            final n = list[i];
                            return Dismissible(
                              key: ValueKey(n.id),
                              direction: DismissDirection.endToStart,
                              onDismissed: (_) => state.deleteNotifs({n.id}),
                              background: Container(
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 18),
                                decoration: BoxDecoration(
                                  color: p.danger,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Icon(Icons.delete_rounded,
                                    color: Colors.white),
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: p.innerCard,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(color: p.glassBorder),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color: p.userBubble,
                                        borderRadius: BorderRadius.circular(11),
                                      ),
                                      child: Icon(
                                        Icons.notifications_active_rounded,
                                        color: p.accent,
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            n.title,
                                            style: TextStyle(
                                              color: p.textMain,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 14.5,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            n.body,
                                            style: TextStyle(
                                              color: p.textSub,
                                              fontSize: 13,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            n.timeLabel,
                                            style: TextStyle(
                                              color: p.textSub.withAlpha(170),
                                              fontSize: 11.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (!n.isRead)
                                      Container(
                                        width: 8,
                                        height: 8,
                                        margin: const EdgeInsets.only(top: 4),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: p.accent,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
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
