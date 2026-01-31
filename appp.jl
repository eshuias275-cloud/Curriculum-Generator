import streamlit as st
import pandas as pd
from datetime import datetime
import json

# Page configuration
st.set_page_config(
    page_title="Gen AI Curriculum Generator",
    page_icon="🤖",
    layout="wide",
    initial_sidebar_state="expanded"
)

# Custom CSS
st.markdown("""
    <style>
    .main-header {
        font-size: 3em;
        font-weight: bold;
        background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
        -webkit-background-clip: text;
        -webkit-text-fill-color: transparent;
        margin-bottom: 10px;
    }
    .semester-card {
        background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
        padding: 20px;
        border-radius: 10px;
        color: white;
        margin: 10px 0;
    }
    .course-box {
        background-color: #f0f2f6;
        padding: 15px;
        border-left: 4px solid #667eea;
        margin: 10px 0;
        border-radius: 5px;
    }
    .capstone-box {
        background-color: #ffe6e6;
        padding: 15px;
        border-left: 4px solid #ff6b6b;
        margin: 10px 0;
        border-radius: 5px;
    }
    .info-box {
        background-color: #e7f3ff;
        padding: 15px;
        border-left: 4px solid #0066cc;
        margin: 10px 0;
        border-radius: 5px;
    }
    </style>
    """, unsafe_allow_html=True)

# Define AI Curriculum Data Structure
ai_courses_database = {
    "Foundations": [
        {"name": "Python Programming Fundamentals", "credits": 4, "hours": 3, "level": "Basic"},
        {"name": "Mathematics for AI (Linear Algebra & Calculus)", "credits": 4, "hours": 3, "level": "Basic"},
        {"name": "Data Structures & Algorithms", "credits": 4, "hours": 3, "level": "Basic"},
        {"name": "Introduction to AI & ML Concepts", "credits": 4, "hours": 2, "level": "Basic"},
    ],
    "Machine Learning": [
        {"name": "Supervised Learning Models", "credits": 4, "hours": 3, "level": "Intermediate"},
        {"name": "Unsupervised Learning & Clustering", "credits": 4, "hours": 3, "level": "Intermediate"},
        {"name": "Feature Engineering & Data Preprocessing", "credits": 4, "hours": 2, "level": "Intermediate"},
        {"name": "Ensemble Methods & Model Optimization", "credits": 4, "hours": 3, "level": "Intermediate"},
    ],
    "Deep Learning": [
        {"name": "Neural Networks Fundamentals", "credits": 4, "hours": 3, "level": "Intermediate"},
        {"name": "Convolutional Neural Networks (CNNs)", "credits": 4, "hours": 3, "level": "Advanced"},
        {"name": "Recurrent Neural Networks & LSTM", "credits": 4, "hours": 3, "level": "Advanced"},
        {"name": "Attention Mechanisms & Transformers", "credits": 4, "hours": 3, "level": "Advanced"},
    ],
    "Generative AI": [
        {"name": "Large Language Models (LLMs)", "credits": 4, "hours": 3, "level": "Advanced"},
        {"name": "Diffusion Models & GANs", "credits": 4, "hours": 3, "level": "Advanced"},
        {"name": "Prompt Engineering & Fine-tuning", "credits": 4, "hours": 2, "level": "Advanced"},
        {"name": "RAG Systems & Vector Databases", "credits": 4, "hours": 3, "level": "Advanced"},
    ],
    "NLP": [
        {"name": "Natural Language Processing Basics", "credits": 4, "hours": 3, "level": "Intermediate"},
        {"name": "Text Classification & Sentiment Analysis", "credits": 4, "hours": 2, "level": "Intermediate"},
        {"name": "Advanced NLP & Semantic Understanding", "credits": 4, "hours": 3, "level": "Advanced"},
        {"name": "Language Model Applications", "credits": 4, "hours": 3, "level": "Advanced"},
    ],
    "Computer Vision": [
        {"name": "Image Processing Fundamentals", "credits": 4, "hours": 3, "level": "Intermediate"},
        {"name": "Object Detection & Segmentation", "credits": 4, "hours": 3, "level": "Advanced"},
        {"name": "Advanced Vision Models & Applications", "credits": 4, "hours": 3, "level": "Advanced"},
        {"name": "Multimodal AI & Vision-Language Models", "credits": 4, "hours": 3, "level": "Advanced"},
    ],
    "Practical Applications": [
        {"name": "ML Ops & Model Deployment", "credits": 4, "hours": 2, "level": "Advanced"},
        {"name": "AI Ethics & Responsible AI", "credits": 4, "hours": 2, "level": "Advanced"},
        {"name": "Cloud AI Platforms & APIs", "credits": 4, "hours": 2, "level": "Intermediate"},
        {"name": "AI System Design & Architecture", "credits": 4, "hours": 3, "level": "Advanced"},
    ]
}

# Capstone Guidelines
capstone_guidelines = {
    "Semester 4 Capstone Project": {
        "duration": "16 weeks",
        "credits": 8,
        "objective": "Develop an end-to-end AI/ML solution addressing real-world problems",
        "requirements": [
            "Problem Statement: Clear definition with industry relevance",
            "Data Pipeline: Data collection, cleaning, and preprocessing",
            "Model Development: Implementation of appropriate AI/ML algorithms",
            "Evaluation Metrics: Comprehensive performance analysis",
            "Documentation: Technical report with reproducibility",
            "Presentation: Demonstrate results and insights"
        ],
        "project_categories": [
            "Generative AI Application (LLM, Image Generation)",
            "Computer Vision Solution (Detection, Recognition)",
            "NLP Application (Chatbot, Text Analysis)",
            "Predictive Analytics System",
            "Recommendation System",
            "Autonomous Decision System"
        ]
    }
}

# Initialize session state
if 'curriculum' not in st.session_state:
    st.session_state.curriculum = None
if 'generated' not in st.session_state:
    st.session_state.generated = False

# Header
st.markdown("<h1 class='main-header'>🤖 Gen AI Curriculum Generator</h1>", unsafe_allow_html=True)
st.markdown("Generate a comprehensive AI curriculum tailored to your specifications", help="Create semester-wise curriculum with 20-25 weekly hours")

# Sidebar for User Input
st.sidebar.header("Curriculum Specifications")
st.sidebar.markdown("---")

# User Input Parameters
specialization = st.sidebar.selectbox(
    "🎯 Specialization Focus",
    ["Balanced AI", "Machine Learning", "Deep Learning", "Generative AI", "NLP", "Computer Vision"]
)

duration_semesters = st.sidebar.slider(
    "📅 Number of Semesters",
    min_value=4,
    max_value=8,
    value=4,
    help="Standard AI program is 4 semesters minimum"
)

weekly_hours = st.sidebar.slider(
    "⏰ Weekly Study Hours",
    min_value=20,
    max_value=30,
    value=25,
    step=1,
    help="Balance between coursework and practical application"
)

include_capstone = st.sidebar.checkbox(
    "🎓 Include Capstone Project",
    value=True,
    help="Final semester includes capstone project"
)

industry_focus = st.sidebar.multiselect(
    "🏢 Industry Applications",
    ["Healthcare AI", "Finance AI", "Computer Vision", "NLP Systems", "Autonomous Systems", "Recommendation Engine"],
    default=["NLP Systems", "Computer Vision"]
)

st.sidebar.markdown("---")

# Generate Button
if st.sidebar.button("🚀 Generate Curriculum", type="primary", use_container_width=True):
    st.session_state.generated = True

# Main Content Area
if st.session_state.generated:
    # Create curriculum structure
    def generate_curriculum():
        curriculum = {}
        
        # Define semester progression
        semester_progression = [
            {
                "name": "Semester 1: Foundations",
                "focus": "Foundations",
                "courses": ["Python Programming Fundamentals", "Mathematics for AI (Linear Algebra & Calculus)", 
                           "Data Structures & Algorithms", "Introduction to AI & ML Concepts"]
            },
            {
                "name": "Semester 2: Core Machine Learning",
                "focus": "Machine Learning",
                "courses": ["Supervised Learning Models", "Unsupervised Learning & Clustering",
                           "Feature Engineering & Data Preprocessing", "Natural Language Processing Basics"]
            },
            {
                "name": "Semester 3: Advanced Topics",
                "focus": "Deep Learning",
                "courses": ["Neural Networks Fundamentals", "Convolutional Neural Networks (CNNs)",
                           "Recurrent Neural Networks & LSTM", "Advanced NLP & Semantic Understanding"]
            },
            {
                "name": "Semester 4: Specialization & Capstone",
                "focus": "Generative AI",
                "courses": ["Large Language Models (LLMs)", "Attention Mechanisms & Transformers",
                           "Prompt Engineering & Fine-tuning", "AI Ethics & Responsible AI"]
            }
        ]
        
        # Add extra semesters if needed
        if duration_semesters > 4:
            for i in range(duration_semesters - 4):
                semester_progression.append({
                    "name": f"Semester {5+i}: Advanced Specialization",
                    "focus": "Practical Applications",
                    "courses": ["ML Ops & Model Deployment", "Cloud AI Platforms & APIs",
                               "Advanced Vision Models & Applications", "AI System Design & Architecture"]
                })
        
        for idx, semester_info in enumerate(semester_progression[:duration_semesters]):
            curriculum[semester_info["name"]] = {
                "courses": [],
                "total_credits": 0,
                "total_hours": 0
            }
            
            for course_name in semester_info["courses"]:
                for category, courses in ai_courses_database.items():
                    for course in courses:
                        if course["name"] == course_name:
                            curriculum[semester_info["name"]]["courses"].append(course)
                            curriculum[semester_info["name"]]["total_credits"] += course["credits"]
                            curriculum[semester_info["name"]]["total_hours"] += course["hours"]
                            break
        
        return curriculum
    
    curriculum = generate_curriculum()
    
    # Display Summary Statistics
    col1, col2, col3, col4 = st.columns(4)
    
    total_courses = sum(len(sem["courses"]) for sem in curriculum.values())
    total_credits = sum(sem["total_credits"] for sem in curriculum.values())
    total_study_hours = sum(sem["total_hours"] for sem in curriculum.values())
    avg_weekly_hours = weekly_hours
    
    with col1:
        st.metric("Total Courses", total_courses)
    with col2:
        st.metric("Total Credits", total_credits)
    with col3:
        st.metric("Study Hours/Week", avg_weekly_hours)
    with col4:
        st.metric("Total Semesters", duration_semesters)
    
    st.markdown("---")
    
    # Display Curriculum by Semester
    st.header("📚 Curriculum Overview")
    
    for semester_name, semester_data in curriculum.items():
        with st.container():
            st.markdown(f"<div class='semester-card'><h3>{semester_name}</h3></div>", unsafe_allow_html=True)
            
            # Semester Summary
            col1, col2, col3 = st.columns(3)
            with col1:
                st.info(f"**Total Credits:** {semester_data['total_credits']}")
            with col2:
                st.info(f"**Weekly Hours:** {semester_data['total_hours']}")
            with col3:
                st.info(f"**Courses:** {len(semester_data['courses'])}")
            
            # Display Courses
            for course in semester_data["courses"]:
                level_color = {
                    "Basic": "🟢",
                    "Intermediate": "🟡",
                    "Advanced": "🔴"
                }
                st.markdown(
                    f"""
                    <div class='course-box'>
                    <b>{level_color.get(course['level'], '⚪')} {course['name']}</b><br>
                    Credits: {course['credits']} | Weekly Hours: {course['hours']} | Level: {course['level']}
                    </div>
                    """,
                    unsafe_allow_html=True
                )
            
            st.markdown("---")
    
    # Capstone Guidelines
    if include_capstone:
        st.header("🎓 Capstone Project Guidelines")
        
        capstone = capstone_guidelines["Semester 4 Capstone Project"]
        
        col1, col2, col3 = st.columns(3)
        with col1:
            st.metric("Duration", capstone["duration"])
        with col2:
            st.metric("Credits", capstone["credits"])
        with col3:
            st.metric("Final Semester", "Yes")
        
        st.subheader("Objectives")
        st.markdown(f"**{capstone['objective']}**")
        
        st.subheader("Requirements")
        for i, req in enumerate(capstone["requirements"], 1):
            st.markdown(f"**{i}. {req}**")
        
        st.subheader("Project Categories")
        cols = st.columns(2)
        for idx, category in enumerate(capstone["project_categories"]):
            with cols[idx % 2]:
                st.markdown(
                    f"""
                    <div class='capstone-box'>
                    <b>{category}</b>
                    </div>
                    """,
                    unsafe_allow_html=True
                )
    
    # Industry Applications
    if industry_focus:
        st.header("🏢 Industry Applications & Focus Areas")
        
        industry_details = {
            "Healthcare AI": [
                "Medical Image Analysis",
                "Disease Prediction Models",
                "Clinical NLP Systems",
                "Drug Discovery AI"
            ],
            "Finance AI": [
                "Fraud Detection",
                "Algorithmic Trading",
                "Risk Analysis",
                "Credit Scoring"
            ],
            "Computer Vision": [
                "Object Detection",
                "Facial Recognition",
                "Video Analysis",
                "Scene Understanding"
            ],
            "NLP Systems": 
