# Myocardial_Infarction_CDSS
This project is a clinical decision support system for triaging and diagnosing myocardial infarction (MI) commonly known as heart attack.  
It consists of:

## Python Backend (Risk-Scoring Engine)
- Weighted clinical risk factor scoring
- Troponin/STEMI logic
- ICD-10, SNOMED CT, OPCS-4 coding
- Console interface with user login
- Diagnosis history + matplotlib statistics

## R Shiny Frontend (Royal Blue & White UI)
- Modern dashboard interface
- Login screen
- Checkbox-based risk assessment UI
- Dynamic diagnosis output
- NICE guideline link
- Diagnosis history table
- Risk distribution visualisation

---

## Folder Structure
heart-attack-cdss/
│
├── python-backend/
│ └── mi_cdss.py
│
└── shiny-app/
└── app.R


## How to Run the Python App
Open your computer’s Command Prompt or Terminal.

Go to the folder called Myocardial_Infarction_CDSS.

Run the file named MI_CDSS_Python_Program.py.

Follow the on-screen instructions.

## How to Run the R Shiny App
Make sure R and RStudio are installed.

Open RStudio.

Open the file inside the folder called shiny-app (the file is named app.R).

Click the “Run App” button in RStudio.

The app will open and you can use it normally.

## Future Improvements

These features can be added in later versions:

A shared database so Python and R Shiny use the same patient history

A proper login system with user accounts

Deployment online using ShinyApps.io

A machine-learning model for prediction

A REST API connecting the Python backend to any front-end
