from django.urls import path

from .views import (
    AchievementDetailView,
    DisciplineDetailView,
    MyPortfolioHomeView,
    StudentAchievementCreateView,
    StudentDisciplineCreateView,
    StudentPortfolioAcademicHistoryView,
    StudentPortfolioDisciplineAchievementsView,
    StudentPortfolioHomeView,
)

urlpatterns = [
    path("my/", MyPortfolioHomeView.as_view(), name="portfolio-my-home"),
    path("students/<uuid:student_id>/", StudentPortfolioHomeView.as_view(), name="portfolio-student-home"),

    path("students/<uuid:student_id>/academic-history/", StudentPortfolioAcademicHistoryView.as_view(), name="portfolio-academic-history"),

    path("students/<uuid:student_id>/discipline-achievements/", StudentPortfolioDisciplineAchievementsView.as_view(), name="portfolio-discipline-achievements"),
    path("students/<uuid:student_id>/discipline/", StudentDisciplineCreateView.as_view(), name="portfolio-discipline-create"),
    path("discipline/<uuid:entry_id>/", DisciplineDetailView.as_view(), name="portfolio-discipline-detail"),
    path("students/<uuid:student_id>/achievements/", StudentAchievementCreateView.as_view(), name="portfolio-achievement-create"),
    path("achievements/<uuid:entry_id>/", AchievementDetailView.as_view(), name="portfolio-achievement-detail"),
]
