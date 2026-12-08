# %% [markdown]
# # Week 3 - Forecasting Questions Phase
# Human Resources Dataset. Tools: Python (pandas, scikit-learn, Matplotlib).
#
# **Forecasting questions**
# 1. How many people will we hire in 2023-2025 (overall and by department)?
# 2. Where will employee satisfaction, work-life balance and ratings be in 2023-2025?
# 3. Which current employees are most likely to leave (flight-risk model)?
# 4. What salary should we expect for an employee with a given profile and tenure?
# 5. Can manager ratings be predicted from satisfaction, training and self-rating?

# %%
import os, warnings
import numpy as np, pandas as pd
import matplotlib
if not os.environ.get("MPLBACKEND") and not hasattr(__builtins__, "get_ipython") and "get_ipython" not in globals():
    matplotlib.use("Agg")
import matplotlib.pyplot as plt
from scipy import stats
from sklearn.model_selection import train_test_split, StratifiedKFold, KFold, cross_val_score, cross_val_predict
from sklearn.compose import ColumnTransformer
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import OneHotEncoder, StandardScaler
from sklearn.linear_model import LogisticRegression, LinearRegression, Ridge
from sklearn.ensemble import RandomForestClassifier, GradientBoostingRegressor, RandomForestRegressor
from sklearn.inspection import permutation_importance
from sklearn.metrics import roc_auc_score, roc_curve, confusion_matrix, r2_score, mean_absolute_error
warnings.filterwarnings("ignore")

DATA = os.environ.get("HR_DATA_DIR", ".")      # folder holding the cleaned CSVs
OUT = os.environ.get("HR_OUT_DIR", "plots")
os.makedirs(OUT, exist_ok=True)

BLUE, ORANGE, AQUA, RED, GRAY = "#2a78d6", "#eb6834", "#1baf7a", "#e34948", "#8a8a85"
INK, MUTED = "#222222", "#6b6b66"
plt.rcParams.update({"figure.facecolor": "white", "axes.facecolor": "white", "axes.edgecolor": "#c9c9c4",
    "axes.labelcolor": INK, "text.color": INK, "xtick.color": MUTED, "ytick.color": MUTED,
    "axes.spines.top": False, "axes.spines.right": False, "axes.grid": True, "grid.color": "#ececE8",
    "grid.linewidth": 0.8, "axes.axisbelow": True, "font.size": 10, "axes.titlesize": 12,
    "axes.titleweight": "bold", "axes.titlelocation": "left", "legend.frameon": False})

def save(fig, name):
    fig.savefig(f"{OUT}/{name}.png", dpi=200, bbox_inches="tight")
    plt.show()

emp = pd.read_csv(f"{DATA}/Employee_cleaned.csv", parse_dates=["HireDate"])
perf = pd.read_csv(f"{DATA}/PerformanceRating_cleaned.csv", parse_dates=["ReviewDate"])
emp["Left"] = (emp.Attrition == "Yes").astype(int)
print(emp.shape, perf.shape)

def trend_forecast(years, y, future, w=None):
    """OLS linear trend + 95% prediction interval."""
    x = np.asarray(years, float); y = np.asarray(y, float)
    n = len(x); b, a = np.polyfit(x, y, 1)
    res = y - (a + b * x); s = np.sqrt((res ** 2).sum() / (n - 2))
    xf = np.asarray(future, float)
    se = s * np.sqrt(1 + 1 / n + (xf - x.mean()) ** 2 / ((x - x.mean()) ** 2).sum())
    t = stats.t.ppf(0.975, n - 2); pred = a + b * xf
    p = stats.linregress(x, y).pvalue
    return pred, pred - t * se, pred + t * se, b, p

# %% [markdown]
# ## Q1. How many employees will we hire in 2023-2025?
# Hires per year (2012-2022) with a linear-trend forecast and 95% prediction interval.

# %%
emp["HireYear"] = emp.HireDate.dt.year
hires = emp.groupby("HireYear").size()
yrs = hires.index.values; fut = np.array([2023, 2024, 2025])
pred, lo, hi, slope, pval = trend_forecast(yrs, hires.values, fut)
print("Hires/yr trend slope %.2f per year (p=%.2f)" % (slope, pval)); print(dict(zip(fut, pred.round(0))))

fig, ax = plt.subplots(figsize=(8.5, 4.5))
ax.bar(yrs, hires.values, color=BLUE, width=0.65, label="Actual hires")
ax.plot(np.r_[yrs[-1], fut], np.r_[hires.values[-1], pred], color=ORANGE, lw=2, marker="o", label="Forecast")
ax.fill_between(fut, lo, hi, color=ORANGE, alpha=0.18, label="95% prediction interval")
for x_, p_ in zip(fut, pred): ax.annotate(f"{p_:.0f}", (x_, p_), textcoords="offset points", xytext=(0, 8), ha="center", color=INK)
ax.set_xticks(list(yrs) + list(fut)); ax.set_ylim(0, max(hi.max(), hires.max()) * 1.3)
ax.set_title("Hiring forecast: about %d hires a year, no meaningful trend (p=%.2f)" % (round(pred.mean()), pval))
ax.set_ylabel("New hires"); ax.legend(loc="upper left", ncol=3); save(fig, "q1_hiring_forecast_total")

# by department
dept = emp.groupby(["HireYear", "Department"]).size().unstack(fill_value=0)
fig, axes = plt.subplots(1, len(dept.columns), figsize=(11, 3.8), sharex=True)
rows = []
for ax, d, c in zip(axes, dept.columns, [BLUE, ORANGE, AQUA, RED]):
    pr, l, h, sl, pv = trend_forecast(dept.index, dept[d], fut)
    ax.plot(dept.index, dept[d], color=c, lw=2, marker="o", ms=4)
    ax.plot(np.r_[2022, fut], np.r_[dept[d].iloc[-1], pr], color=c, lw=2, ls="--", marker="o", ms=4)
    ax.fill_between(fut, l, h, color=c, alpha=0.15); ax.set_title(d, fontsize=11)
    ax.set_xticks([2012, 2017, 2022, 2025]); ax.set_ylim(bottom=0)
    rows.append({"Department": d, **{f"{y_}": round(v) for y_, v in zip(fut, pr)}, "Trend/yr": round(sl, 2), "p": round(pv, 2)})
axes[0].set_ylabel("New hires")
fig.suptitle("Hires by department - actual (solid) and 2023-2025 forecast (dashed)", x=0.01, ha="left", fontweight="bold")
fig.tight_layout(); save(fig, "q1_hiring_forecast_by_department")
print(pd.DataFrame(rows))
pd.DataFrame(rows).to_csv(f"{OUT}/q1_hiring_forecast_by_department.csv", index=False)

# %% [markdown]
# ## Q2. Where will satisfaction, work-life balance and ratings be in 2023-2025?
# Yearly average per metric (review-level), linear trend + 95% prediction interval.

# %%
perf["Year"] = perf.ReviewDate.dt.year
perf["TrainingUptake"] = perf.TrainingOpportunitiesTaken / perf.TrainingOpportunitiesWithinYear.replace(0, np.nan)
metrics = {"JobSatisfaction": "Job satisfaction", "EnvironmentSatisfaction": "Environment satisfaction",
           "RelationshipSatisfaction": "Relationship satisfaction", "WorkLifeBalance": "Work-life balance",
           "ManagerRating": "Manager rating", "SelfRating": "Self rating"}
yearly = perf.groupby("Year")[list(metrics)].mean()
fig, axes = plt.subplots(2, 3, figsize=(12, 6.5), sharex=True)
trows = []
for ax, (col, label) in zip(axes.ravel(), metrics.items()):
    y = yearly[col]; pr, l, h, sl, pv = trend_forecast(y.index, y.values, fut)
    sig = pv < 0.05; c = RED if (sig and sl < 0) else (AQUA if sig else BLUE)
    ax.plot(y.index, y.values, color=c, lw=2, marker="o", ms=4)
    ax.plot(np.r_[2022, fut], np.r_[y.iloc[-1], pr], color=c, lw=2, ls="--", marker="o", ms=4)
    ax.fill_between(fut, l, h, color=c, alpha=0.15)
    ax.set_title(label, fontsize=11); ax.set_ylim(3.0, 4.4)
    ax.text(0.02, 0.05, f"{sl:+.3f}/yr  p={pv:.3f}" + ("  (significant)" if sig else "  (flat)"), transform=ax.transAxes, color=MUTED, fontsize=9)
    ax.set_xticks([2013, 2016, 2019, 2022, 2025])
    trows.append({"Metric": label, "2022 actual": round(y.iloc[-1], 2), **{f"{a} forecast": round(b, 2) for a, b in zip(fut, pr)}, "Slope/yr": round(sl, 3), "p": round(pv, 3)})
fig.suptitle("Yearly average score (1-5): actual, 2023-2025 forecast and 95% interval. Red = significant decline", x=0.01, ha="left", fontweight="bold")
fig.tight_layout(); save(fig, "q2_satisfaction_rating_forecast")
tdf = pd.DataFrame(trows); print(tdf.to_string(index=False)); tdf.to_csv(f"{OUT}/q2_satisfaction_forecast.csv", index=False)

# %% [markdown]
# ## Q3. Which current employees are most likely to leave? (flight-risk model)
# Target: Attrition = Yes (237 of 1,470). Employee-table features only, so all 1,470 can be scored.
# Models compared with 5-fold stratified cross-validated ROC-AUC.

# %%
# protected attributes (Gender, Ethnicity) are deliberately NOT used to score attrition risk
cat = ["BusinessTravel", "Department", "State", "EducationField", "JobRole", "MaritalStatus", "OverTime"]
num = ["Age", "DistanceFromHome_KM", "Education", "Salary", "StockOptionLevel", "YearsAtCompany",
       "YearsInMostRecentRole", "YearsSinceLastPromotion", "YearsWithCurrManager"]
X = emp[cat + num]; y = emp.Left
def pre(scale):
    return ColumnTransformer([("c", OneHotEncoder(handle_unknown="ignore"), cat),
                              ("n", StandardScaler() if scale else "passthrough", num)])
models = {"Logistic regression": Pipeline([("p", pre(True)), ("m", LogisticRegression(max_iter=2000, class_weight="balanced", C=0.3))]),
          "Random forest": Pipeline([("p", pre(False)), ("m", RandomForestClassifier(400, min_samples_leaf=5, class_weight="balanced_subsample", random_state=0, n_jobs=-1))])}
skf = StratifiedKFold(5, shuffle=True, random_state=0)
cv = {k: cross_val_score(m, X, y, cv=skf, scoring="roc_auc") for k, m in models.items()}
for k, v in cv.items(): print(f"{k}: CV AUC {v.mean():.3f} +/- {v.std():.3f}")
best = max(cv, key=lambda k: cv[k].mean()); print("Best:", best)

Xtr, Xte, ytr, yte = train_test_split(X, y, test_size=0.25, stratify=y, random_state=1)
fig, axes = plt.subplots(1, 2, figsize=(11, 4.6))
for (k, m), c in zip(models.items(), [BLUE, ORANGE]):
    m.fit(Xtr, ytr); pr_ = m.predict_proba(Xte)[:, 1]; f, t, _ = roc_curve(yte, pr_)
    axes[0].plot(f, t, color=c, lw=2, label=f"{k} (AUC {roc_auc_score(yte, pr_):.2f})")
axes[0].plot([0, 1], [0, 1], color=GRAY, ls=":", label="Random guess")
axes[0].set_xlabel("False positive rate"); axes[0].set_ylabel("True positive rate"); axes[0].set_title("Attrition model: ROC curve (hold-out 25%)"); axes[0].legend(loc="lower right")
final = models[best]; final.fit(Xtr, ytr)
pi = permutation_importance(final, Xte, yte, scoring="roc_auc", n_repeats=15, random_state=0)
imp = pd.Series(pi.importances_mean, index=X.columns).sort_values().tail(8)
axes[1].barh(imp.index, imp.values, color=BLUE, height=0.6); axes[1].set_xlabel("Drop in AUC when feature is shuffled")
axes[1].set_title(f"What drives attrition ({best})"); axes[1].grid(axis="y", visible=False)
fig.tight_layout(); save(fig, "q3_attrition_model_performance_drivers")
print(imp.sort_values(ascending=False))

# threshold view on hold-out
pt = final.predict_proba(Xte)[:, 1]; thr = np.quantile(pt, 0.75)
cm = confusion_matrix(yte, pt >= thr); print("Top 25%% flagged: precision %.2f recall %.2f (base rate %.2f)" % (cm[1,1]/cm[:,1].sum(), cm[1,1]/cm[1].sum(), yte.mean()))

# score current employees with out-of-fold predictions (no employee scored by a model that saw them)
emp["RiskScore"] = cross_val_predict(models[best], X, y, cv=skf, method="predict_proba")[:, 1]
cur = emp[emp.Left == 0].copy()
cur["RiskBand"] = pd.qcut(cur.RiskScore, [0, .7, .9, 1], labels=["Low", "Medium", "High"])
cur.sort_values("RiskScore", ascending=False)[["EmployeeID", "FirstName", "LastName", "Department", "JobRole", "OverTime", "YearsAtCompany", "Salary", "RiskScore", "RiskBand"]].to_csv(f"{OUT}/q3_flight_risk_current_employees.csv", index=False)

fig, axes = plt.subplots(1, 2, figsize=(11, 4.4))
dec = pd.qcut(emp.RiskScore, 10, labels=False) + 1
rate = emp.groupby(dec).Left.mean() * 100
axes[0].bar(rate.index, rate.values, color=[RED if i >= 9 else BLUE for i in rate.index], width=0.7)
axes[0].axhline(emp.Left.mean() * 100, color=GRAY, ls=":"); axes[0].text(1, emp.Left.mean() * 100 + 1, "Company average %.1f%%" % (emp.Left.mean() * 100), color=MUTED)
axes[0].set_xlabel("Risk decile (1 = lowest predicted risk)"); axes[0].set_ylabel("Actual attrition rate (%)"); axes[0].set_xticks(range(1, 11))
axes[0].set_title("Model check: actual attrition by risk decile")
hi_r = cur[cur.RiskBand == "High"].groupby("JobRole").size().sort_values()
axes[1].barh(hi_r.index, hi_r.values, color=RED, height=0.6); axes[1].grid(axis="y", visible=False)
axes[1].set_title("Current high-risk employees by job role"); axes[1].set_xlabel("Employees (top 10% risk)")
fig.tight_layout(); save(fig, "q3_flight_risk_deciles_and_roles")
print(cur.RiskBand.value_counts())

# %% [markdown]
# ## Q4. What salary should we expect for a given profile and tenure?

# %%
Xs = emp[cat + [c for c in num if c != "Salary"]]; ys = emp.Salary
cs = [c for c in Xs.columns if c in cat]; ns = [c for c in Xs.columns if c in num]
def pre2(scale): return ColumnTransformer([("c", OneHotEncoder(handle_unknown="ignore"), cs), ("n", StandardScaler() if scale else "passthrough", ns)])
reg = {"Linear regression": Pipeline([("p", pre2(True)), ("m", Ridge(1.0))]),
       "Gradient boosting": Pipeline([("p", pre2(False)), ("m", GradientBoostingRegressor(n_estimators=250, max_depth=3, learning_rate=0.05, random_state=0))])}
kf = KFold(5, shuffle=True, random_state=0); res = {}
for k, m in reg.items():
    r2 = cross_val_score(m, Xs, ys, cv=kf, scoring="r2"); mae = -cross_val_score(m, Xs, ys, cv=kf, scoring="neg_mean_absolute_error")
    res[k] = (r2.mean(), mae.mean()); print(f"{k}: CV R2 {r2.mean():.3f}, MAE {mae.mean():,.0f}")
bk = max(res, key=lambda k: res[k][0]); oof = cross_val_predict(reg[bk], Xs, ys, cv=kf)
reg[bk].fit(Xs, ys)

fig, axes = plt.subplots(1, 2, figsize=(11, 4.8))
axes[0].scatter(ys / 1000, oof / 1000, s=8, alpha=0.35, color=BLUE, edgecolor="none")
lim = [ys.min() / 1000, ys.max() / 1000]; axes[0].plot(lim, lim, color=ORANGE, lw=1.5)
axes[0].set_xlabel("Actual salary ($k)"); axes[0].set_ylabel("Predicted salary ($k, cross-validated)")
axes[0].set_title(f"Salary model: R² = {res[bk][0]:.2f}, MAE = ${res[bk][1]/1000:.0f}k"); axes[0].text(0.03, 0.9, "Orange line = perfect prediction", transform=axes[0].transAxes, color=MUTED)
# actual vs model-predicted average salary by job role (cross-validated predictions)
rr = pd.DataFrame({"Role": emp.JobRole, "Actual": ys, "Pred": oof}).groupby("Role").mean().sort_values("Actual") / 1000
yy = np.arange(len(rr)); h = 0.38
axes[1].barh(yy + h / 2, rr.Actual, height=h, color=BLUE, label="Actual average")
axes[1].barh(yy - h / 2, rr.Pred, height=h, color=ORANGE, label="Model prediction")
axes[1].set_yticks(yy); axes[1].set_yticklabels(rr.index, fontsize=8); axes[1].grid(axis="y", visible=False)
axes[1].set_xlabel("Average salary ($k)"); axes[1].legend(loc="lower right")
axes[1].set_title("Job role drives salary; tenure barely does (r = %.2f)" % emp[["YearsAtCompany", "Salary"]].corr().iloc[0, 1])
fig.tight_layout(); save(fig, "q4_salary_prediction")
print(emp[["YearsAtCompany", "Salary"]].corr().iloc[0, 1])

# %% [markdown]
# ## Q5. Can manager ratings be predicted?
# Review-level features: satisfaction scores, training, self-rating. Compared to a "predict the mean" baseline.

# %%
feat = ["EnvironmentSatisfaction", "JobSatisfaction", "RelationshipSatisfaction", "WorkLifeBalance",
        "TrainingOpportunitiesWithinYear", "TrainingOpportunitiesTaken", "SelfRating"]
pm = perf.merge(emp[["EmployeeID", "Age", "Salary", "YearsAtCompany", "JobRole", "Department", "OverTime"]], on="EmployeeID")
Xp = pm[feat + ["Age", "Salary", "YearsAtCompany", "OverTime", "Department"]]; yp = pm.ManagerRating
pp = ColumnTransformer([("c", OneHotEncoder(), ["OverTime", "Department"]), ("n", "passthrough", feat + ["Age", "Salary", "YearsAtCompany"])])
from sklearn.model_selection import GroupKFold
gkf = GroupKFold(5); grp = pm.EmployeeID
rf = Pipeline([("p", pp), ("m", RandomForestRegressor(300, min_samples_leaf=20, random_state=0, n_jobs=-1))])
r2 = cross_val_score(rf, Xp, yp, cv=gkf, groups=grp, scoring="r2"); mae = -cross_val_score(rf, Xp, yp, cv=gkf, groups=grp, scoring="neg_mean_absolute_error")
base_mae = np.mean(np.abs(yp - yp.mean()))
print(f"Manager-rating model (grouped CV): R2 {r2.mean():.3f}, MAE {mae.mean():.3f} vs baseline MAE {base_mae:.3f}")
rf.fit(Xp, yp); pip = permutation_importance(rf, Xp, yp, n_repeats=5, random_state=0, scoring="r2")
imp2 = pd.Series(pip.importances_mean, index=Xp.columns).sort_values().tail(8)
oofp = cross_val_predict(rf, Xp, yp, cv=gkf, groups=grp)
fig, axes = plt.subplots(1, 2, figsize=(11, 4.4))
mean_by = pd.Series(oofp).groupby(yp.values).mean()
axes[0].bar(mean_by.index, mean_by.values, color=BLUE, width=0.6); axes[0].plot([1, 5], [yp.mean()] * 2, color=GRAY, ls=":")
axes[0].set_xlabel("Actual manager rating"); axes[0].set_ylabel("Average predicted rating"); axes[0].set_ylim(1, 5)
axes[0].set_title(f"Predicted vs actual manager rating (R\u00b2 = {r2.mean():.2f})")
axes[1].barh(imp2.index, imp2.values, color=BLUE, height=0.6); axes[1].grid(axis="y", visible=False); axes[1].set_xlabel("Drop in R² when shuffled")
axes[1].set_title("Strongest predictors of manager rating"); fig.tight_layout(); save(fig, "q5_manager_rating_prediction")
print(imp2.sort_values(ascending=False))
