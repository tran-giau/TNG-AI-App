import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/tng_models.dart';
import '../state/app_state.dart';
import '../theme/tng_theme.dart';
import '../widgets/liquid_glass.dart';

class AccountManageScreen extends StatelessWidget {
  final AppState state;
  const AccountManageScreen({super.key, required this.state});

  Future<void> _pickAvatar(BuildContext context) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        imageQuality: 88,
      );
      if (picked != null) {
        await state.updateActiveAccount((a) => a.copyWith(avatarPath: picked.path));
      }
    } catch (_) {}
  }

  void _openTextEdit({
    required BuildContext context,
    required Offset origin,
    required String title,
    required String hint,
    required String initial,
    TextInputType keyboardType = TextInputType.text,
    required Future<void> Function(String val) onSave,
  }) {
    final ctrl = TextEditingController(text: initial);
    showIosMorphDialog(
      context: context,
      origin: origin,
      builder: (ctx) {
        final p = TngPalette.of(ctx);
        return LiquidGlassBox(
          borderRadius: 28,
          padding: const EdgeInsets.all(22),
          child: SizedBox(
            width: 340,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: p.textMain,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: ctrl,
                  keyboardType: keyboardType,
                  autofocus: true,
                  style: TextStyle(color: p.textMain, fontSize: 15),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: TextStyle(color: p.textSub),
                    filled: true,
                    fillColor: p.innerCard,
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: p.glassBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: p.glassBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: p.accent, width: 1.5),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _DialogPillBtn(
                        label: 'Hủy',
                        onTap: () => Navigator.pop(ctx),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _DialogPillBtn(
                        label: 'Lưu',
                        primary: true,
                        onTap: () async {
                          final v = ctrl.text.trim();
                          if (v.isNotEmpty) {
                            await onSave(v);
                          }
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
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

  void _openGenderDialog(BuildContext context, Offset origin) {
    final acc = state.activeAccount;
    String selected = acc.gender.isEmpty ? 'Nam' : acc.gender;
    showIosMorphDialog(
      context: context,
      origin: origin,
      builder: (ctx) {
        final p = TngPalette.of(ctx);
        return StatefulBuilder(
          builder: (ctx, setLocal) => LiquidGlassBox(
            borderRadius: 28,
            padding: const EdgeInsets.all(22),
            child: SizedBox(
              width: 340,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Giới tính',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: p.textMain,
                    ),
                  ),
                  const SizedBox(height: 14),
                  for (final opt in ['Nam', 'Nữ', 'Khác', 'Không muốn tiết lộ'])
                    SpringTap(
                      onTap: () => setLocal(() => selected = opt),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 13),
                        decoration: BoxDecoration(
                          color: selected == opt ? p.userBubble : p.innerCard,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected == opt ? p.accent : p.glassBorder,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(opt, style: TextStyle(color: p.textMain, fontSize: 15)),
                            if (selected == opt)
                              Icon(Icons.check_circle_rounded, color: p.accent, size: 20),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _DialogPillBtn(
                          label: 'Hủy',
                          onTap: () => Navigator.pop(ctx),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _DialogPillBtn(
                          label: 'Lưu',
                          primary: true,
                          onTap: () async {
                            await state.updateActiveAccount(
                              (a) => a.copyWith(gender: selected),
                            );
                            if (ctx.mounted) Navigator.pop(ctx);
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _openDobDialog(BuildContext context, Offset origin) {
    final parts = state.activeAccount.dob.split('/');
    final dCtrl = TextEditingController(text: parts.isNotEmpty ? parts[0] : '');
    final mCtrl = TextEditingController(text: parts.length > 1 ? parts[1] : '');
    final yCtrl = TextEditingController(text: parts.length > 2 ? parts[2] : '');

    showIosMorphDialog(
      context: context,
      origin: origin,
      builder: (ctx) {
        final p = TngPalette.of(ctx);
        Widget numBox(TextEditingController c, String hint) => Expanded(
              child: TextField(
                controller: c,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                style: TextStyle(color: p.textMain, fontSize: 16),
                decoration: InputDecoration(
                  hintText: hint,
                  hintStyle: TextStyle(color: p.textSub),
                  filled: true,
                  fillColor: p.innerCard,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: p.glassBorder),
                  ),
                ),
              ),
            );
        return LiquidGlassBox(
          borderRadius: 28,
          padding: const EdgeInsets.all(22),
          child: SizedBox(
            width: 340,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Ngày sinh',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: p.textMain,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    numBox(dCtrl, 'DD'),
                    const SizedBox(width: 8),
                    numBox(mCtrl, 'MM'),
                    const SizedBox(width: 8),
                    numBox(yCtrl, 'YYYY'),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _DialogPillBtn(
                        label: 'Hủy',
                        onTap: () => Navigator.pop(ctx),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _DialogPillBtn(
                        label: 'Lưu',
                        primary: true,
                        onTap: () async {
                          final d = dCtrl.text.trim();
                          final m = mCtrl.text.trim();
                          final y = yCtrl.text.trim();
                          if (d.isNotEmpty && m.isNotEmpty && y.isNotEmpty) {
                            await state.updateActiveAccount(
                              (a) => a.copyWith(dob: '$d/$m/$y'),
                            );
                          }
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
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

  void _openRealNameDialog(BuildContext context, Offset origin) {
    final nameCtrl = TextEditingController();
    final cccdCtrl = TextEditingController();
    showIosMorphDialog(
      context: context,
      origin: origin,
      builder: (ctx) {
        final p = TngPalette.of(ctx);
        return LiquidGlassBox(
          borderRadius: 28,
          padding: const EdgeInsets.all(22),
          child: SizedBox(
            width: 340,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Xác thực định danh',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: p.textMain,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Nhập thông tin CCCD/CMND của bạn',
                  style: TextStyle(fontSize: 13, color: p.textSub),
                ),
                const SizedBox(height: 16),
                _buildField(p, nameCtrl, 'Họ và tên'),
                const SizedBox(height: 10),
                _buildField(p, cccdCtrl, 'Số CCCD/CMND'),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _DialogPillBtn(
                        label: 'Hủy',
                        onTap: () => Navigator.pop(ctx),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _DialogPillBtn(
                        label: 'Lưu',
                        primary: true,
                        onTap: () async {
                          final n = nameCtrl.text.trim();
                          final c = cccdCtrl.text.trim();
                          if (n.isNotEmpty && c.isNotEmpty) {
                            final masked = c.length >= 3 ? '${c.substring(0, 3)}***' : '$c***';
                            await state.updateActiveAccount(
                              (a) => a.copyWith(realName: 'Đã xác minh ($masked)'),
                            );
                          }
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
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

  void _openLinkedManager({
    required BuildContext context,
    required Offset origin,
    required String title,
    required String sub,
    required String p1Hint,
    required String p2Hint,
    required List<LinkedItem> Function(TngAccount) getter,
    required TngAccount Function(TngAccount, List<LinkedItem>) setter,
  }) {
    showIosMorphDialog(
      context: context,
      origin: origin,
      builder: (ctx) => AnimatedBuilder(
        animation: state,
        builder: (ctx, _) {
          final p = TngPalette.of(ctx);
          final items = getter(state.activeAccount);
          return LiquidGlassBox(
            borderRadius: 28,
            padding: const EdgeInsets.all(22),
            child: SizedBox(
              width: 350,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: p.textMain,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(sub, style: TextStyle(fontSize: 13, color: p.textSub)),
                  const SizedBox(height: 16),
                  if (items.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 26),
                      decoration: BoxDecoration(
                        color: p.innerCard,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: p.glassBorder),
                      ),
                      child: Text(
                        'Chưa có dữ liệu nào.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: p.textSub, fontSize: 14),
                      ),
                    )
                  else
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 220),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, i) {
                          final it = items[i];
                          return Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: p.innerCard,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: p.glassBorder),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        it.name,
                                        style: TextStyle(
                                          color: p.textMain,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      if (it.detail.isNotEmpty)
                                        Text(
                                          it.detail,
                                          style: TextStyle(
                                            color: p.textSub,
                                            fontSize: 12.5,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(Icons.delete_outline_rounded,
                                      color: p.danger, size: 20),
                                  onPressed: () {
                                    final next = items
                                        .where((x) => x.id != it.id)
                                        .toList();
                                    state.updateActiveAccount(
                                        (a) => setter(a, next));
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: _DialogPillBtn(
                      label: '+ Thêm mới',
                      primary: true,
                      onTap: () {
                        final c1 = TextEditingController();
                        final c2 = TextEditingController();
                        showIosMorphDialog(
                          context: ctx,
                          origin: origin,
                          builder: (addCtx) {
                            final p2 = TngPalette.of(addCtx);
                            return LiquidGlassBox(
                              borderRadius: 26,
                              padding: const EdgeInsets.all(22),
                              child: SizedBox(
                                width: 330,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Thêm $title',
                                      style: TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w600,
                                        color: p2.textMain,
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    _buildField(p2, c1, p1Hint),
                                    const SizedBox(height: 10),
                                    _buildField(p2, c2, p2Hint),
                                    const SizedBox(height: 18),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _DialogPillBtn(
                                            label: 'Hủy',
                                            onTap: () => Navigator.pop(addCtx),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: _DialogPillBtn(
                                            label: 'Lưu',
                                            primary: true,
                                            onTap: () async {
                                              if (c1.text.trim().isNotEmpty) {
                                                final next = [
                                                  ...getter(state.activeAccount),
                                                  LinkedItem(
                                                    id: DateTime.now()
                                                        .millisecondsSinceEpoch
                                                        .toString(),
                                                    name: c1.text.trim(),
                                                    detail: c2.text.trim(),
                                                  ),
                                                ];
                                                await state.updateActiveAccount(
                                                    (a) => setter(a, next));
                                              }
                                              if (addCtx.mounted) {
                                                Navigator.pop(addCtx);
                                              }
                                            },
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
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: _DialogPillBtn(
                      label: 'Đóng',
                      onTap: () => Navigator.pop(ctx),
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

  Widget _buildField(TngPalette p, TextEditingController c, String hint) {
    return TextField(
      controller: c,
      style: TextStyle(color: p.textMain, fontSize: 15),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: p.textSub),
        filled: true,
        fillColor: p.innerCard,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.glassBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.glassBorder),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final p = TngPalette.of(context);
        final acc = state.activeAccount;
        final initial = acc.name.isNotEmpty ? acc.name[0].toUpperCase() : 'K';

        Widget avatarWidget = Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Color(acc.colorValue),
            image: acc.avatarPath != null && File(acc.avatarPath!).existsSync()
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
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                )
              : null,
        );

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
              'Tài khoản TNG AI',
              style: TextStyle(
                color: p.textMain,
                fontWeight: FontWeight.w600,
                fontSize: 18,
              ),
            ),
            centerTitle: true,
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
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
              children: [
                _AmGroupCard(
                  children: [
                    _AmRow(
                      label: 'Hình ảnh hồ sơ',
                      trailing: avatarWidget,
                      onTapOrigin: (pos) => _pickAvatar(context),
                    ),
                    _AmRow(
                      label: 'Tên hiển thị',
                      value: acc.name.isEmpty ? 'Chưa thiết lập' : acc.name,
                      onTapOrigin: (pos) => _openTextEdit(
                        context: context,
                        origin: pos,
                        title: 'Tên hiển thị mới',
                        hint: 'Nhập tên hiển thị...',
                        initial: acc.name,
                        onSave: (v) => state.updateActiveAccount((a) => a.copyWith(name: v)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _AmGroupCard(
                  children: [
                    _AmRow(
                      label: 'Giới tính',
                      value: acc.gender.isEmpty ? 'Chưa được thiết lập' : acc.gender,
                      onTapOrigin: (pos) => _openGenderDialog(context, pos),
                    ),
                    _AmRow(
                      label: 'Ngày sinh',
                      value: acc.dob.isEmpty ? 'Chưa được thiết lập' : acc.dob,
                      onTapOrigin: (pos) => _openDobDialog(context, pos),
                    ),
                    _AmRow(
                      label: 'Số di động',
                      value: acc.phone.isEmpty ? 'Chưa được thiết lập' : acc.phone,
                      onTapOrigin: (pos) => _openTextEdit(
                        context: context,
                        origin: pos,
                        title: 'Số di động mới',
                        hint: 'Nhập số điện thoại...',
                        initial: acc.phone,
                        keyboardType: TextInputType.phone,
                        onSave: (v) => state.updateActiveAccount((a) => a.copyWith(phone: v)),
                      ),
                    ),
                    _AmRow(
                      label: 'Địa chỉ Gmail',
                      value: acc.email.isEmpty ? 'Chưa được thiết lập' : acc.email,
                      onTapOrigin: (pos) => _openTextEdit(
                        context: context,
                        origin: pos,
                        title: 'Địa chỉ Gmail mới',
                        hint: 'example@gmail.com',
                        initial: acc.email,
                        keyboardType: TextInputType.emailAddress,
                        onSave: (v) => state.updateActiveAccount((a) => a.copyWith(email: v)),
                      ),
                    ),
                    _AmRow(
                      label: 'Liên hệ phục hồi',
                      value: acc.recovery.isEmpty
                          ? 'Chưa được thiết lập'
                          : '${acc.recovery.length} liên hệ',
                      onTapOrigin: (pos) => _openLinkedManager(
                        context: context,
                        origin: pos,
                        title: 'Liên hệ khôi phục',
                        sub: 'Email hoặc SĐT dự phòng khi mất quyền truy cập',
                        p1Hint: 'Tên phương thức (Email/SĐT)',
                        p2Hint: 'Thông tin liên hệ',
                        getter: (a) => a.recovery,
                        setter: (a, list) => a.copyWith(recovery: list),
                      ),
                    ),
                    _AmRow(
                      label: 'Tài khoản bên thứ ba',
                      value: acc.thirdParty.isEmpty
                          ? 'Chưa liên kết'
                          : '${acc.thirdParty.length} liên kết',
                      onTapOrigin: (pos) => _openLinkedManager(
                        context: context,
                        origin: pos,
                        title: 'Tài khoản bên thứ ba',
                        sub: 'Các dịch vụ mạng xã hội đã liên kết',
                        p1Hint: 'Nền tảng (Google, Facebook...)',
                        p2Hint: 'Tên tài khoản',
                        getter: (a) => a.thirdParty,
                        setter: (a, list) => a.copyWith(thirdParty: list),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _AmGroupCard(
                  children: [
                    _AmRow(
                      label: 'Xác thực tên thật',
                      value: acc.realName.isEmpty ? 'Chưa xác minh' : acc.realName,
                      onTapOrigin: (pos) => _openRealNameDialog(context, pos),
                    ),
                    _AmRow(
                      label: 'Tài khoản trẻ em',
                      value: acc.childAcc.isEmpty
                          ? 'Chưa đặt'
                          : '${acc.childAcc.length} tài khoản',
                      onTapOrigin: (pos) => _openLinkedManager(
                        context: context,
                        origin: pos,
                        title: 'Tài khoản trẻ em',
                        sub: 'Quản lý các tài khoản gia đình đã liên kết',
                        p1Hint: 'Tên tài khoản trẻ em',
                        p2Hint: 'Địa chỉ Gmail',
                        getter: (a) => a.childAcc,
                        setter: (a, list) => a.copyWith(childAcc: list),
                      ),
                    ),
                    _AmRow(
                      label: 'Quản lý địa chỉ',
                      value: acc.address.isEmpty
                          ? 'Chưa đặt'
                          : '${acc.address.length} địa chỉ',
                      onTapOrigin: (pos) => _openLinkedManager(
                        context: context,
                        origin: pos,
                        title: 'Quản lý địa chỉ',
                        sub: 'Các địa chỉ cá nhân đã lưu',
                        p1Hint: 'Nhãn (Nhà riêng, Công ty...)',
                        p2Hint: 'Địa chỉ chi tiết',
                        getter: (a) => a.address,
                        setter: (a, list) => a.copyWith(address: list),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                SpringTap(
                  onTapWithOrigin: (pos) {
                    showIosMorphDialog(
                      context: context,
                      origin: pos,
                      builder: (ctx) {
                        final p2 = TngPalette.of(ctx);
                        return LiquidGlassBox(
                          borderRadius: 28,
                          padding: const EdgeInsets.all(24),
                          child: SizedBox(
                            width: 330,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.logout_rounded, color: p2.danger, size: 36),
                                const SizedBox(height: 12),
                                Text(
                                  'Đăng xuất tài khoản?',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: p2.textMain,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Ứng dụng sẽ quay về tài khoản Khách mặc định.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: p2.textSub, fontSize: 14),
                                ),
                                const SizedBox(height: 20),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _DialogPillBtn(
                                        label: 'Hủy',
                                        onTap: () => Navigator.pop(ctx),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: _DialogPillBtn(
                                        label: 'Đăng xuất',
                                        danger: true,
                                        onTap: () async {
                                          await state.logoutToGuest();
                                          if (ctx.mounted) Navigator.pop(ctx);
                                        },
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
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    decoration: BoxDecoration(
                      color: p.danger.withAlpha(32),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: p.danger.withAlpha(88)),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Đăng xuất',
                      style: TextStyle(
                        color: p.danger,
                        fontWeight: FontWeight.w600,
                        fontSize: 15.5,
                      ),
                    ),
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

class _AmGroupCard extends StatelessWidget {
  final List<Widget> children;
  const _AmGroupCard({required this.children});

  @override
  Widget build(BuildContext context) {
    final p = TngPalette.of(context);
    return LiquidGlassBox(
      borderRadius: 22,
      blur: 14,
      child: Column(
        children: [
          for (int i = 0; i < children.length; i++) ...[
            children[i],
            if (i < children.length - 1)
              Divider(height: 1, indent: 18, endIndent: 18, color: p.divider),
          ],
        ],
      ),
    );
  }
}

class _AmRow extends StatelessWidget {
  final String label;
  final String? value;
  final Widget? trailing;
  final void Function(Offset pos) onTapOrigin;

  const _AmRow({
    required this.label,
    this.value,
    this.trailing,
    required this.onTapOrigin,
  });

  @override
  Widget build(BuildContext context) {
    final p = TngPalette.of(context);
    return SpringTap(
      pressedScale: 0.97,
      onTapWithOrigin: onTapOrigin,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
        child: Row(
          children: [
            Text(
              label,
              style: TextStyle(
                color: p.textMain,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (trailing != null)
                    trailing!
                  else
                    Flexible(
                      child: Text(
                        value ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: TextStyle(color: p.textSub, fontSize: 14),
                      ),
                    ),
                  const SizedBox(width: 6),
                  Icon(Icons.chevron_right_rounded, color: p.textSub, size: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DialogPillBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool primary;
  final bool danger;

  const _DialogPillBtn({
    required this.label,
    required this.onTap,
    this.primary = false,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = TngPalette.of(context);
    final bg = danger
        ? p.danger.withAlpha(48)
        : primary
            ? p.accent.withAlpha(56)
            : p.innerCard;
    final fg = danger
        ? p.danger
        : primary
            ? p.accent
            : p.textMain;
    final bd = danger
        ? p.danger.withAlpha(110)
        : primary
            ? p.accent.withAlpha(110)
            : p.glassBorder;

    return SpringTap(
      onTap: onTap,
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: bd),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: fg,
            fontWeight: FontWeight.w600,
            fontSize: 14.5,
          ),
        ),
      ),
    );
  }
}
