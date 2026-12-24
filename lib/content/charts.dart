import '../data/chart_models.dart';

/// The charts as they came from the paper the guardian uses at home.
/// Every item below is read off those images, not invented.
class ChartSeed {
  const ChartSeed({
    required this.id,
    required this.title,
    required this.kind,
    required this.items,
  });

  final String id;
  final String title;
  final ChartKind kind;
  final List<String> items;
}

/// جدول مهام اليوم: سبعة بنود في سبعة أيام، مجموعه ٤٩ كما في الورقة.
const kChartSeeds = <ChartSeed>[
  ChartSeed(
    id: 'tasks',
    title: 'مهام اليوم',
    kind: ChartKind.weekly,
    items: [
      'أستيقظ مبكرًا',
      'أغسل أسناني',
      'أرتب غرفتي',
      'الصلاة في وقتها',
      'الأكل الصحي',
      'المذاكرة والقرآن',
      'طاعة الوالدين',
    ],
  ),
  ChartSeed(
    id: 'behaviour',
    title: 'جدول السلوكيات',
    kind: ChartKind.weekly,
    items: [
      'تجديد النية',
      'بر الوالدين',
      'الاستماع إلى صفحة من القرآن',
      'الفجر',
      'الضحى',
      'الظهر',
      'العصر',
      'المغرب',
      'العشاء',
      'أذكار الصباح والمساء',
      'قراءة الأذكار قبل النوم',
      'لم أتشاجر مع أخوتي',
      'لم أكذب',
      'لم أصرخ',
      'لم أبالغ بمشاهدة التلفاز',
      'لم أضايق الآخرين',
      'ارتديت ملابسي بنفسي',
      'نظمت غرفتي',
      'غسلت أسناني',
    ],
  ),
  ChartSeed(
    id: 'adhkar_morning',
    title: 'أذكار الصباح',
    kind: ChartKind.weekly,
    items: [
      'أعوذ بالله من الشيطان الرجيم',
      'بسم الله الذي لا يضر مع اسمه شيء في الأرض ولا في السماء وهو السميع العليم (٣ مرات)',
      'رضيت بالله ربًا وبالإسلام دينًا وبمحمد ﷺ نبيًا',
      'اللهم إني أسألك علمًا نافعًا ورزقًا طيبًا وعملًا متقبلًا',
      'سبحان الله وبحمده (١٠٠ مرة)',
      'لا حول ولا قوة إلا بالله',
    ],
  ),
  ChartSeed(
    id: 'adhkar_evening',
    title: 'أذكار المساء',
    kind: ChartKind.weekly,
    items: [
      'أعوذ بالله من الشيطان الرجيم',
      'أمسينا وأمسى الملك لله، والحمد لله، لا إله إلا الله وحده لا شريك له',
      'اللهم بك أمسينا وبك نحيا وبك نموت وإليك المصير',
      'سبحان الله وبحمده (١٠٠ مرة)',
      'اللهم إني أمسيت أشهدك وأشهد حملة عرشك وملائكتك أنك أنت الله لا إله إلا أنت',
      'آية الكرسي',
    ],
  ),
  ChartSeed(
    id: 'homework',
    title: 'جدول الواجبات',
    kind: ChartKind.weekly,
    items: [
      'واجبات',
      'مذاكرة',
      'قراءة',
      'تجهيز الحقيبة',
      'ترتيب المكتب',
    ],
  ),
  ChartSeed(
    id: 'home_duties',
    title: 'واجباتي في المنزل',
    kind: ChartKind.checklist,
    items: [
      'أكون صادقًا دائمًا',
      'أحترم عائلتي وأتحدث بلطف',
      'أرتب ألعابي بعد الانتهاء',
      'أساعد في الأعمال المنزلية',
      'أحافظ على نظافة المنزل',
      'أحافظ على هدوء المنزل',
      'أوفر الماء والكهرباء',
      'أذاكر دروسي باجتهاد',
      'أساعد في إعداد الطعام',
      'أحافظ على أغراضي الخاصة',
    ],
  ),
  ChartSeed(
    id: 'study_steps',
    title: 'خطوات المذاكرة',
    kind: ChartKind.checklist,
    items: [
      'أركّز',
      'أحلّ',
      'أتحرك',
      'أكمل',
      'أنجزت!',
    ],
  ),
  ChartSeed(
    id: 'study_routine',
    title: 'روتين المذاكرة اليومي',
    kind: ChartKind.checklist,
    items: [
      'أحجز مكان المذاكرة (٥ دقائق)',
      'المادة الأولى: مذاكرة أو واجب (١٥ دقيقة)',
      'استراحة حركة (٥ دقائق)',
      'المادة الثانية: مذاكرة أو واجب (١٥ دقيقة)',
      'استراحة (٥ دقائق)',
      'مراجعة سريعة (١٠ دقائق)',
      'وقت اللعب بعد الإنجاز',
    ],
  ),
];

/// The charts a child starts with before the guardian changes anything.
const kDefaultAssignedCharts = ['tasks', 'behaviour', 'adhkar_morning', 'home_duties'];
