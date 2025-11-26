#importing relevant libraries
import matplotlib.pyplot as plt
from collections import Counter

#statistics module
def visualize_statistics():
    if not Diagnosis_history:
        print(" History unavailable yet.")
        return

    print(" Generating statistics")

    # Risk level classification
    levels = {
        "low": 0,
        "moderate": 0,
        "high": 0
    }

    for log in Diagnosis_history:
        if "Low risk" in log:
            levels["low"] += 1
        elif "Moderate risk" in log:
            levels["moderate"] += 1
        elif "High risk" in log:
            levels["high"] += 1

    # Plotting bar chart
    labels = ["Low Risk", "Moderate Risk", "High Risk"]
    values = [levels["low"], levels["moderate"], levels["high"]]

    plt.figure(figsize=(6, 4))
    plt.bar(labels, values, color=["green", "orange", "red"])
    plt.title("MI Risk Level Distribution")
    plt.xlabel("Risk Categories")
    plt.ylabel("Number of Diagnoses")
    plt.tight_layout()
    plt.show()

#access module
access_details = {'Emmanuel Okeudo':{'password': 2413267}}
def validate_user(): #function for signing user in
  print("SIGN IN")
  user_id = input("Enter your name: ")
  try:
    password = int(input("Enter your password: "))
  except ValueError:
    print("Invalid input. Please enter a valid password.")
    return None


  if user_id in access_details and access_details[user_id]['password']==password:
    print(f"Welcome to the Myocardial Infarction Diagnostic Support, {user_id}")
    return user_id
  else:
    print("Access denied. Invalid user_id or password.")
    return None


Diagnosis_history = []

#independent variables
NICE_Guideline = "https://www.nice.org.uk/guidance/cg95/chapter/Recommendations#people-presenting-with-acute-chest-pain"
STEMI_ICD10_Code = "121.3"
NSTEMI_ICD10_Code = "121.4"
ASPIRIN_SNOMEDCT_Code = "387458008"
TICAGRELOR_SNOMEDCT_Code = "1010542009"
PCI_OPCS4_Code = "K75"
ANGIO_OPCS4_Code = "K63.4"


#weighting the risk factors
risk_weight = {"Patient 40 years or above": 1, "Pain radiating to the left jaw/neck/arm": 1.5,"Previous history of chest pain": 1.5, "Family history of MI": 1,"Patient is a smoker": 1.5, "Hyperlipidemia history": 1, "Hperglycemic history":1, "Hypertension history": 1,"Troponin > 0.04":2, "ST-segment elevation":2}

#assessing and scoring risk factors
def assess_risk_factors():
  print("Assessing Risk Factors")
  risk_score = 0
  risk_factors = {}
  for factor, weight in risk_weight.items():

    answer = (input(f"{factor}? (1 for yes, 0 for no): "))
    try:
      if int(answer) == 1:
        risk_factors[factor]=weight
        risk_score += weight
      else:
        risk_factors[factor]=0
    except ValueError:
      print("Invalid input. Please enter a valid answer (1 or 0).")
      risk_factors[factor]=0
  return risk_score, risk_factors


#Diagnosis with clinical suggestions
def diagnosis (score, risk_factors):
  troponin = risk_factors ["Troponin > 0.04"] > 0
  st_elevation = risk_factors ["ST-segment elevation"] > 0
  log = f"Risk Score: {score:.1f},Troponin: {troponin}, ST-segment elevation: {st_elevation} -"

  print("\n--- Diagnosis ---")
  if score <= 3.5:
    suggestion = (f"Low risk of MI. Administer 300mg of aspirin (SNOMED CT Code: {ASPIRIN_SNOMEDCT_Code}). Use clincal judgment to consider other pathology.")
  elif 4 <=score<=6.5:
    suggestion = (f"Moderate risk of MI. Administer 300mg of aspirin (SNOMED CT Code: {ASPIRIN_SNOMEDCT_Code}). Monitor patient and use clinical judgement to consider other pathology.")
  elif score > 6.5:
    if st_elevation and troponin:
      suggestion = (f"High risk of acute STEMI (ICD-10 Code: {STEMI_ICD10_Code}). Administer 300mg of aspirin (SNOMED CT Code: {ASPIRIN_SNOMEDCT_Code}) and ticalgrelor (SNOMED CT Code: {TICAGRELOR_SNOMEDCT_Code}). If symptoms persist, consider coronary angiography (OPCS-4 Code: {ANGIO_OPCS4_Code}) and urgent PCI (OPCS-4 Code: {PCI_OPCS4_Code}.)")
    elif troponin:
      suggestion = (f"High risk of acute NSTEMI (ICD-10 Code: {NSTEMI_ICD10_Code}). Administer 300mg of aspirin (SNOMED CT Code: {ASPIRIN_SNOMEDCT_Code}) and ticalgrelor (SNOMED CT Code: {TICAGRELOR_SNOMEDCT_Code}). If symptoms persist, consider coronary angiography (OPCS-4 Code: {ANGIO_OPCS4_Code}) and urgent PCI (OPCS-4 Code: {PCI_OPCS4_Code}.)")
    else:
      suggestion = (f"High risk of acute STEMI (ICD-10 Code: {STEMI_ICD10_Code}). Administer 300mg of aspirin (SNOMED CT Code: {ASPIRIN_SNOMEDCT_Code}) and ticalgrelor (SNOMED CT Code: {TICAGRELOR_SNOMEDCT_Code}). If symptoms persist, consider coronary angiography (OPCS-4 Code: {ANGIO_OPCS4_Code}) and urgent PCI  (OPCS-4 Code: {PCI_OPCS4_Code}.)")

  log += suggestion
  Diagnosis_history.append(log)
  print(suggestion)




 #Display Menu
def main_menu():
  while True:
    print("Menu")
    print("1.Quick MI Diagnosis ")
    print("2.Diagnosis History")
    print("3.Guideline")
    print("4.Statistics")
    print("5.Exit")
    user_choice = input("Enter your choice: ")
    if user_choice == "1":
      score, risk_factors = assess_risk_factors()
      diagnosis(score, risk_factors)
    elif user_choice == "2":
      print("Diagnosis History")
      for log in Diagnosis_history:
        print(log)
    elif user_choice == "3":
      print(f"Follow the link to view NICE guideline for MI diagnosis:{NICE_Guideline}")
    elif user_choice == "4":
      visualize_statistics()
    elif user_choice == "5":
      print("Thank you for using Myocardial Infarction Diagnostic Support. Goodbye!")
      break
    else:
      print("Invalid selection. Please choose a valid option.")

#calling the menu to work
if __name__ == "__main__":
  while True:
    user_id = validate_user()
    if user_id:
       main_menu()
       break
