import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../routes/routes.dart';
import '../../controllers/user_pref_controller.dart';
import '../../models/user_pref.dart';

class RegisterPreferencePage extends StatefulWidget {
  const RegisterPreferencePage({super.key});

  @override
  State<RegisterPreferencePage> createState() => _RegisterPreferencePageState();
}

class _RegisterPreferencePageState extends State<RegisterPreferencePage> {
  // 可選的攝影類型
  final List<String> allGenres = ['自然景物', '人物', '街景', '靜物', '夜景'];
  String? selectedGenre;

  // 輸入與選擇
  final TextEditingController goalController = TextEditingController();
  String selectedTone = 'supportive';
  final List<String> toneOptions = ['supportive', 'direct', 'playful'];

  bool isLoading = false;

  @override
  void dispose() {
    goalController.dispose();
    super.dispose();
  }

  void _submit() async {
    final goal = goalController.text.trim();
    final genre = selectedGenre;
    final tone = selectedTone;

    if (genre == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('請選擇一個攝影偏好')),
        );
      }
      return;
    }

    if (mounted) {
      setState(() => isLoading = true);
    }

    final pref = UserPref(goal: goal.isNotEmpty ? goal : null, genre: genre, tone: tone);
    final userPrefController = Provider.of<UserPrefController>(context, listen: false);
    try {
      await userPrefController.savePreference(pref: pref);
      if (mounted) {
        Navigator.pushReplacementNamed(context, Routes.home);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('儲存失敗：$e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: const BackButton(), elevation: 0),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Column(
                children: const [
                  Text("個人偏好設定", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Text("請填寫下列資訊來獲得更好的回饋體驗", style: TextStyle(color: Colors.grey)),
                ],
              ),
            ),
            const Divider(),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("你的學習目標"),
                    const SizedBox(height: 8),
                    TextField(
                      controller: goalController,
                      decoration: const InputDecoration(
                        hintText: "例如：想學會拍出專業感作品",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 24),

                    const Text("攝影風格偏好（單選）"),
                    Wrap(
                      spacing: 8,
                      children: allGenres.map((tag) {
                        final selected = selectedGenre == tag;
                        return ChoiceChip(
                          label: Text(tag),
                          selected: selected,
                          onSelected: (_) => setState(() => selectedGenre = tag),
                          selectedColor: const Color(0x334A749E),
                          labelStyle: TextStyle(
                            color: selected ? const Color(0xFF4A749E) : Colors.black,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),

                    const Text("偏好回饋語氣（Tone）"),
                    Column(
                      children: toneOptions.map((tone) {
                        return RadioListTile<String>(
                          title: Text({
                            'supportive': '溫和鼓勵',
                            'direct': '直接重點',
                            'playful': '幽默輕鬆'
                          }[tone]!),
                          value: tone,
                          groupValue: selectedTone,
                          onChanged: (val) => setState(() => selectedTone = val!),
                          activeColor: const Color(0xFF4A749E),
                          contentPadding: EdgeInsets.zero,
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4A749E),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("完成設定"),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
