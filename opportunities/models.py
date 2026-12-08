
from django.db import models


class Opportunity(models.Model):

    OPPORTUNITY_TYPES = [
        ('scholarship', 'منحة دراسية'),
        ('course', 'دورة تدريبية'),
        ('training', 'تدريب عملي'),
        ('exchange', 'تبادل طلابي'),
        ('competition', 'مسابقة'),
        ('volunteer', 'تطوع'),
    ]

    TARGET_LEVELS = [
        ('all', 'جميع المستويات'),
        ('bachelor', 'بكالوريوس'),
        ('master', 'ماجستير'),
        ('phd', 'دكتوراه'),
    ]

    title = models.CharField(
        max_length=200,
        verbose_name="اسم الفرصة"
    )

    description = models.TextField(
        verbose_name="الوصف"
    )

    opp_type = models.CharField(
        max_length=50,
        choices=OPPORTUNITY_TYPES,
        default='scholarship',
        verbose_name="نوع الفرصة"
    )

    provider = models.CharField(
        max_length=200,
        verbose_name="الجهة",
        blank=True,
        null=True
    )

    country = models.CharField(
        max_length=100,
        verbose_name="الدولة",
        blank=True,
        null=True
    )

    target_major = models.CharField(
        max_length=300,
        verbose_name="التخصصات المطلوبة",
        help_text="مثال: نظم معلومات, هندسة, طب"
    )

    min_gpa = models.FloatField(
        default=0.0,
        verbose_name="أقل معدل مطلوب"
    )

    required_language = models.CharField(
        max_length=100,
        verbose_name="اللغة المطلوبة",
        blank=True,
        null=True
    )

    target_level = models.CharField(
        max_length=20,
        choices=TARGET_LEVELS,
        default='all',
        verbose_name="المستوى الدراسي المطلوب"
    )

    deadline = models.DateField(
        verbose_name="الموعد النهائي",
        blank=True,
        null=True
    )

    official_link = models.URLField(
        verbose_name="رابط المصدر الرسمي",
        blank=True,
        null=True
    )

    application_link = models.URLField(
        verbose_name="رابط التقديم",
        blank=True,
        null=True
    )

    created_at = models.DateTimeField(
        auto_now_add=True
    )

    def __str__(self):
        return self.title
