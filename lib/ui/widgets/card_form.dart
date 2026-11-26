import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:keyboard_actions/keyboard_actions.dart';
import 'package:wallet/hive_adapters/WalletAdapter.dart';
import 'package:wallet/ui/theme.dart';
import 'package:wallet/ui/widgets/wallet_card_view.dart';

class ExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var text = newValue.text.replaceAll('/', '');
    if (text.length > 2) {
      text = '${text.substring(0, 2)}/${text.substring(2)}';
    }
    if (text.length > 5) {
      text = text.substring(0, 5);
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// Shared add/edit form with a live card preview.
class CardForm extends StatefulWidget {
  const CardForm({
    super.key,
    required this.title,
    required this.submitLabel,
    required this.onSubmit,
    this.initial,
  });

  final String title;
  final String submitLabel;
  final WalletAdapter? initial;
  final void Function(WalletAdapter wallet) onSubmit;

  @override
  State<CardForm> createState() => _CardFormState();
}

class _CardFormState extends State<CardForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _cardNicknameController;
  late final TextEditingController _cardNumberController;
  late final TextEditingController _holderNameController;
  late final TextEditingController _expDateController;
  late final TextEditingController _cvvController;

  final FocusNode _nicknameFocus = FocusNode();
  final FocusNode _cardNumberFocus = FocusNode();
  final FocusNode _holderNameFocus = FocusNode();
  final FocusNode _expDateFocus = FocusNode();
  final FocusNode _cvvFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    final wallet = widget.initial;
    _cardNicknameController = TextEditingController(text: wallet?.cardNickname);
    _cardNumberController = TextEditingController(text: wallet?.cardNumber.toString());
    _holderNameController = TextEditingController(text: wallet?.holderName);
    _expDateController = TextEditingController(text: wallet?.expiry);
    _cvvController = TextEditingController(text: wallet?.cvv);
  }

  @override
  void dispose() {
    _cardNicknameController.dispose();
    _cardNumberController.dispose();
    _holderNameController.dispose();
    _expDateController.dispose();
    _cvvController.dispose();
    _nicknameFocus.dispose();
    _cardNumberFocus.dispose();
    _holderNameFocus.dispose();
    _expDateFocus.dispose();
    _cvvFocus.dispose();
    super.dispose();
  }

  KeyboardActionsConfig _buildKeyboardActionsConfig(BuildContext context) {
    return KeyboardActionsConfig(
      keyboardActionsPlatform: KeyboardActionsPlatform.ALL,
      keyboardBarColor: AppColors.background,
      nextFocus: true,
      actions: [
        KeyboardActionsItem(focusNode: _nicknameFocus),
        KeyboardActionsItem(focusNode: _cardNumberFocus),
        KeyboardActionsItem(focusNode: _holderNameFocus),
        KeyboardActionsItem(focusNode: _expDateFocus),
        KeyboardActionsItem(
          focusNode: _cvvFocus,
          toolbarButtons: [
            (node) => GestureDetector(
                  onTap: () => node.unfocus(),
                  child: const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Text(
                      'Done',
                      style: TextStyle(color: AppColors.teal, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
          ],
        ),
      ],
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    widget.onSubmit(WalletAdapter(
      _cardNicknameController.text,
      int.parse(_cardNumberController.text),
      _holderNameController.text,
      _expDateController.text,
      _cvvController.text,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final preview = Listenable.merge([
      _cardNicknameController,
      _cardNumberController,
      _holderNameController,
      _expDateController,
    ]);

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Form(
        key: _formKey,
        child: KeyboardActions(
          config: _buildKeyboardActionsConfig(context),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ListenableBuilder(
                  listenable: preview,
                  builder: (context, _) => WalletCardView(
                    nickname: _cardNicknameController.text,
                    cardNumber: _cardNumberController.text,
                    holderName: _holderNameController.text,
                    expiry: _expDateController.text,
                    masked: false,
                  ),
                ),
                const SizedBox(height: 28),
                const Text(
                  'CARD DETAILS',
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 12),
                _textField(
                  'Card nickname',
                  _cardNicknameController,
                  hint: 'e.g. Travel card',
                  maxLength: 20,
                  focusNode: _nicknameFocus,
                  capitalization: TextCapitalization.words,
                ),
                _textField(
                  'Card number',
                  _cardNumberController,
                  hint: '16 digits',
                  isNumeric: true,
                  exactLength: 16,
                  maxLength: 16,
                  formatters: [FilteringTextInputFormatter.digitsOnly],
                  focusNode: _cardNumberFocus,
                ),
                _textField(
                  'Card holder name',
                  _holderNameController,
                  hint: 'Name on card',
                  focusNode: _holderNameFocus,
                  capitalization: TextCapitalization.words,
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _textField(
                        'Expiry',
                        _expDateController,
                        hint: 'MM/YY',
                        isExpiry: true,
                        formatters: [
                          ExpiryFormatter(),
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9/]')),
                          LengthLimitingTextInputFormatter(5),
                        ],
                        useNumericKeyboard: true,
                        focusNode: _expDateFocus,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _textField(
                        'CVV',
                        _cvvController,
                        hint: '3 digits',
                        isNumeric: true,
                        exactLength: 3,
                        maxLength: 3,
                        formatters: [FilteringTextInputFormatter.digitsOnly],
                        focusNode: _cvvFocus,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _submit,
                  child: Text(widget.submitLabel),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _textField(
    String label,
    TextEditingController controller, {
    String? hint,
    int? maxLength,
    bool isNumeric = false,
    bool isExpiry = false,
    int? exactLength,
    List<TextInputFormatter>? formatters,
    FocusNode? focusNode,
    bool useNumericKeyboard = false,
    TextCapitalization capitalization = TextCapitalization.none,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        focusNode: focusNode,
        textCapitalization: capitalization,
        decoration: InputDecoration(labelText: label, hintText: hint),
        inputFormatters: [
          ...?formatters,
          if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
        ],
        keyboardType: useNumericKeyboard || isNumeric ? TextInputType.number : TextInputType.text,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter ${label.toLowerCase()}';
          }
          if (maxLength != null && value.length > maxLength) {
            return 'Must not exceed $maxLength characters';
          }
          if (isNumeric) {
            if (!RegExp(r'^\d+$').hasMatch(value)) {
              return '$label must be a number';
            }
            if (exactLength != null && value.length != exactLength) {
              return 'Must be exactly $exactLength digits';
            }
          }
          if (isExpiry && !RegExp(r'^\d{2}/\d{2}$').hasMatch(value)) {
            return 'Use MM/YY (e.g. 12/25)';
          }
          return null;
        },
      ),
    );
  }
}
