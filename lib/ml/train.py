"""Entrainement du modele ML WaterWise.
- Regression lineaire: prediction de la consommation totale
- Detection de fuite: classifieur logistique (label synthetique a partir des anomalies du dataset)
Lancer: python ml/train.py
"""
import json, numpy as np, pandas as pd
from sklearn.linear_model import LinearRegression, LogisticRegression
from sklearn.preprocessing import StandardScaler
from sklearn.metrics import r2_score, mean_absolute_error, accuracy_score, roc_auc_score

CSV = "assets/data/household_water_consumption.csv"
OUT = "assets/models/model.json"

df = pd.read_csv(CSV)
df["Date"] = pd.to_datetime(df["Date"])
df["dow"] = df["Date"].dt.dayofweek
df["month"] = df["Date"].dt.month

reg_features = ["Bathroom_Liters","Kitchen_Liters","Laundry_Liters","Gardening_Liters","dow","month"]
X = df[reg_features].values; y = df["Total_Liters"].values
reg = LinearRegression().fit(X, y); pred = reg.predict(X)
print(f"Regression  R2={r2_score(y,pred):.4f} MAE={mean_absolute_error(y,pred):.2f}")

# ---- Synthese du label de fuite ----
# Fuite = pic anormal de consommation d'au moins une piece (z-score par foyer > 2) OU total > p95 global.
gstats = df.groupby("Household_ID").agg(['mean','std']).fillna(1.0)
def is_leak(row):
    h = row["Household_ID"]
    for col in ["Bathroom_Liters","Kitchen_Liters","Laundry_Liters","Gardening_Liters"]:
        m = gstats.loc[h,(col,'mean')]; s = gstats.loc[h,(col,'std')] or 1.0
        if abs((row[col]-m)/s) > 2.0:
            return 1
    return 1 if row["Total_Liters"] > df["Total_Liters"].quantile(0.92) else 0

df["leak"] = df.apply(is_leak, axis=1)
print(f"Leaks dans le dataset: {df['leak'].sum()}/{len(df)}")

clf_features = ["Bathroom_Liters","Kitchen_Liters","Laundry_Liters","Gardening_Liters","Total_Liters"]
Xc = df[clf_features].values; yc = df["leak"].values
scaler = StandardScaler().fit(Xc)
Xs = scaler.transform(Xc)
clf = LogisticRegression(max_iter=500, class_weight="balanced").fit(Xs, yc)
yp = clf.predict(Xs); yprob = clf.predict_proba(Xs)[:,1]
print(f"Classifieur ACC={accuracy_score(yc,yp):.3f} AUC={roc_auc_score(yc,yprob):.3f}")

stats = {int(h): {
    "mean_total": float(g["Total_Liters"].mean()),
    "std_total": float(g["Total_Liters"].std() or 1.0),
    "mean_bathroom": float(g["Bathroom_Liters"].mean()),
    "mean_kitchen": float(g["Kitchen_Liters"].mean()),
    "mean_laundry": float(g["Laundry_Liters"].mean()),
    "mean_gardening": float(g["Gardening_Liters"].mean()),
} for h,g in df.groupby("Household_ID")}

json.dump({
    "version": 2,
    "regression": {
        "features": reg_features,
        "coef": reg.coef_.tolist(),
        "intercept": float(reg.intercept_),
        "r2": float(r2_score(y,pred)),
        "mae": float(mean_absolute_error(y,pred)),
    },
    "leak_classifier": {
        "features": clf_features,
        "scaler_mean": scaler.mean_.tolist(),
        "scaler_scale": scaler.scale_.tolist(),
        "coef": clf.coef_[0].tolist(),
        "intercept": float(clf.intercept_[0]),
        "accuracy": float(accuracy_score(yc,yp)),
        "auc": float(roc_auc_score(yc,yprob)),
    },
    "household_stats": stats,
    "global_stats": {
        "mean_total": float(df["Total_Liters"].mean()),
        "std_total": float(df["Total_Liters"].std()),
        "p92_total": float(df["Total_Liters"].quantile(0.92)),
        "p95_total": float(df["Total_Liters"].quantile(0.95)),
    },
}, open(OUT,"w"), indent=2)
print("Ecrit", OUT)
