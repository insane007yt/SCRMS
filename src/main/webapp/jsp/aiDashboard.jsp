<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>SCRMS - AI Analytics Dashboard</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <style>
        .ai-card { 
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border-radius: 15px;
        }
        .risk-high { color: #dc3545; background-color: rgba(220, 53, 69, 0.1); }
        .risk-medium { color: #fd7e14; background-color: rgba(253, 126, 20, 0.1); }
        .risk-low { color: #198754; background-color: rgba(25, 135, 84, 0.1); }
        .prediction-item {
            border-left: 4px solid #667eea;
            background: rgba(102, 126, 234, 0.05);
        }
        .loading-spinner {
            border: 4px solid #f3f3f3;
            border-top: 4px solid #667eea;
            border-radius: 50%;
            width: 40px;
            height: 40px;
            animation: spin 2s linear infinite;
        }
        @keyframes spin {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }
    </style>
</head>
<body class="bg-light">
    <!-- Navigation -->
    <nav class="navbar navbar-expand-lg navbar-dark" style="background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);">
        <div class="container">
            <a class="navbar-brand" href="#"><i class="bi bi-robot me-2"></i>SCRMS AI Analytics</a>
            <div class="navbar-nav ms-auto">
                <c:choose>
                    <c:when test="${sessionScope.user.role == 'STUDENT'}">
                        <a class="nav-link" href="student">Dashboard</a>
                    </c:when>
                    <c:when test="${sessionScope.user.role == 'FACULTY'}">
                        <a class="nav-link" href="faculty">Dashboard</a>
                    </c:when>
                    <c:otherwise>
                        <a class="nav-link" href="admin">Dashboard</a>
                    </c:otherwise>
                </c:choose>
                <a class="nav-link" href="login?logout=true">Logout</a>
            </div>
        </div>
    </nav>

    <div class="container py-4">
        <!-- Header -->
        <div class="row mb-4">
            <div class="col">
                <div class="ai-card p-4">
                    <div class="d-flex align-items-center">
                        <div class="me-3">
                            <i class="bi bi-brain fs-1"></i>
                        </div>
                        <div>
                            <h2 class="mb-1">AI-Powered Analytics</h2>
                            <p class="mb-0 opacity-75">Intelligent insights for better decision making</p>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Navigation Tabs -->
        <ul class="nav nav-tabs" id="aiTabs" role="tablist">
            <li class="nav-item">
                <button class="nav-link active" id="performance-tab" data-bs-toggle="tab" data-bs-target="#performance" type="button">
                    <i class="bi bi-graph-up me-2"></i>Performance Predictions
                </button>
            </li>
            <c:if test="${sessionScope.user.role == 'FACULTY' || sessionScope.user.role == 'ADMIN'}">
                <li class="nav-item">
                    <button class="nav-link" id="maintenance-tab" data-bs-toggle="tab" data-bs-target="#maintenance" type="button">
                        <i class="bi bi-tools me-2"></i>Maintenance Alerts
                    </button>
                </li>
                <li class="nav-item">
                    <button class="nav-link" id="risks-tab" data-bs-toggle="tab" data-bs-target="#risks" type="button">
                        <i class="bi bi-exclamation-triangle me-2"></i>Student Risk Analysis
                    </button>
                </li>
            </c:if>
            <li class="nav-item">
                <button class="nav-link" id="analytics-tab" data-bs-toggle="tab" data-bs-target="#analytics" type="button">
                    <i class="bi bi-bar-chart me-2"></i>Analytics Overview
                </button>
            </li>
        </ul>

        <!-- Tab Content -->
        <div class="tab-content" id="aiTabsContent">
            <!-- Performance Predictions Tab -->
            <div class="tab-pane fade show active" id="performance" role="tabpanel">
                <div class="row mt-4">
                    <div class="col-md-8">
                        <div class="card">
                            <div class="card-header">
                                <h5 class="mb-0"><i class="bi bi-cpu me-2"></i>Performance Predictions</h5>
                            </div>
                            <div class="card-body">
                                <div id="performanceLoading" class="text-center py-4">
                                    <div class="loading-spinner mx-auto mb-3"></div>
                                    <p>Analyzing performance data...</p>
                                </div>
                                <div id="performanceContent" style="display: none;">
                                    <div class="table-responsive">
                                        <table class="table table-hover">
                                            <thead>
                                                <tr>
                                                    <th>Student</th>
                                                    <th>Attendance</th>
                                                    <th>Avg Marks</th>
                                                    <th>Predicted Score</th>
                                                    <th>Risk Level</th>
                                                </tr>
                                            </thead>
                                            <tbody id="performanceTableBody">
                                            </tbody>
                                        </table>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-4">
                        <div class="card">
                            <div class="card-header">
                                <h6 class="mb-0">Risk Summary</h6>
                            </div>
                            <div class="card-body">
                                <canvas id="riskChart" width="200" height="200"></canvas>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Maintenance Predictions Tab -->
            <c:if test="${sessionScope.user.role == 'FACULTY' || sessionScope.user.role == 'ADMIN'}">
                <div class="tab-pane fade" id="maintenance" role="tabpanel">
                    <div class="row mt-4">
                        <div class="col-12">
                            <div class="card">
                                <div class="card-header">
                                    <h5 class="mb-0"><i class="bi bi-wrench me-2"></i>Equipment Maintenance Predictions</h5>
                                </div>
                                <div class="card-body">
                                    <div id="maintenanceLoading" class="text-center py-4">
                                        <div class="loading-spinner mx-auto mb-3"></div>
                                        <p>Analyzing equipment data...</p>
                                    </div>
                                    <div id="maintenanceContent" style="display: none;">
                                        <div class="row mb-3">
                                            <div class="col-md-3">
                                                <div class="card text-white bg-danger">
                                                    <div class="card-body text-center">
                                                        <h4 id="urgentCount">-</h4>
                                                        <small>Urgent</small>
                                                    </div>
                                                </div>
                                            </div>
                                            <div class="col-md-3">
                                                <div class="card text-white bg-warning">
                                                    <div class="card-body text-center">
                                                        <h4 id="highCount">-</h4>
                                                        <small>High Priority</small>
                                                    </div>
                                                </div>
                                            </div>
                                            <div class="col-md-3">
                                                <div class="card text-white bg-info">
                                                    <div class="card-body text-center">
                                                        <h4 id="mediumCount">-</h4>
                                                        <small>Medium Priority</small>
                                                    </div>
                                                </div>
                                            </div>
                                            <div class="col-md-3">
                                                <div class="card text-white bg-success">
                                                    <div class="card-body text-center">
                                                        <h4 id="lowCount">-</h4>
                                                        <small>Low Priority</small>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>
                                        <div class="table-responsive">
                                            <table class="table table-striped">
                                                <thead>
                                                    <tr>
                                                        <th>Equipment</th>
                                                        <th>Current Status</th>
                                                        <th>Usage Hours</th>
                                                        <th>Risk Score</th>
                                                        <th>Priority</th>
                                                        <th>Est. Days</th>
                                                    </tr>
                                                </thead>
                                                <tbody id="maintenanceTableBody">
                                                </tbody>
                                            </table>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Student Risk Analysis Tab -->
                <div class="tab-pane fade" id="risks" role="tabpanel">
                    <div class="row mt-4">
                        <div class="col-12">
                            <div class="card">
                                <div class="card-header">
                                    <h5 class="mb-0"><i class="bi bi-shield-exclamation me-2"></i>Student Risk Analysis</h5>
                                </div>
                                <div class="card-body">
                                    <div id="risksLoading" class="text-center py-4">
                                        <div class="loading-spinner mx-auto mb-3"></div>
                                        <p>Analyzing student risk factors...</p>
                                    </div>
                                    <div id="risksContent" style="display: none;">
                                        <div class="alert alert-info">
                                            <i class="bi bi-info-circle me-2"></i>
                                            <strong id="riskSummaryText">Loading risk analysis...</strong>
                                        </div>
                                        <div id="riskAnalysisList">
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </c:if>

            <!-- Analytics Overview Tab -->
            <div class="tab-pane fade" id="analytics" role="tabpanel">
                <div class="row mt-4">
                    <div class="col-md-6">
                        <div class="card">
                            <div class="card-header">
                                <h6 class="mb-0">Performance Trends</h6>
                            </div>
                            <div class="card-body">
                                <canvas id="trendChart" height="200"></canvas>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="card">
                            <div class="card-header">
                                <h6 class="mb-0">Department Distribution</h6>
                            </div>
                            <div class="card-body">
                                <canvas id="departmentChart" height="200"></canvas>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="row mt-4">
                    <div class="col-12">
                        <div class="card">
                            <div class="card-header">
                                <h6 class="mb-0">System Statistics</h6>
                            </div>
                            <div class="card-body">
                                <div class="row text-center">
                                    <div class="col-md-3">
                                        <h4 id="totalStudentsCount" class="text-primary">-</h4>
                                        <small class="text-muted">Total Students</small>
                                    </div>
                                    <div class="col-md-3">
                                        <h4 id="totalEquipmentCount" class="text-success">-</h4>
                                        <small class="text-muted">Total Equipment</small>
                                    </div>
                                    <div class="col-md-3">
                                        <h4 id="workingEquipmentCount" class="text-info">-</h4>
                                        <small class="text-muted">Working Equipment</small>
                                    </div>
                                    <div class="col-md-3">
                                        <h4 id="utilizationRate" class="text-warning">-</h4>
                                        <small class="text-muted">Utilization Rate</small>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Bootstrap JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    
    <script>
        document.addEventListener('DOMContentLoaded', function() {
            loadPerformancePredictions();
        });

        // Load performance predictions
        function loadPerformancePredictions() {
            fetch('ai?action=performance-predictions')
            .then(response => response.json())
            .then(data => {
                document.getElementById('performanceLoading').style.display = 'none';
                document.getElementById('performanceContent').style.display = 'block';
                
                populatePerformanceTable(data.predictions);
                createRiskChart(data.riskSummary);
            })
            .catch(error => {
                console.error('Error loading performance predictions:', error);
                document.getElementById('performanceLoading').innerHTML = '<div class="alert alert-danger">Error loading predictions</div>';
            });
        }

        function populatePerformanceTable(predictions) {
            const tbody = document.getElementById('performanceTableBody');
            tbody.innerHTML = '';
            
            predictions.forEach(pred => {
                const row = document.createElement('tr');
                const riskClass = pred.riskLevel === 'HIGH' ? 'risk-high' : 
                                pred.riskLevel === 'MEDIUM' ? 'risk-medium' : 'risk-low';
                
                row.innerHTML = `
                    <td><strong>${pred.studentName}</strong><br><small class="text-muted">${pred.department || ''}</small></td>
                    <td>${pred.attendanceRate}%</td>
                    <td>${pred.avgMarks}</td>
                    <td>${pred.predictedPerformance}</td>
                    <td><span class="badge ${riskClass}">${pred.riskLevel}</span></td>
                `;
                tbody.appendChild(row);
            });
        }

        function createRiskChart(riskSummary) {
            const ctx = document.getElementById('riskChart');
            new Chart(ctx, {
                type: 'doughnut',
                data: {
                    labels: ['High Risk', 'Medium Risk', 'Low Risk'],
                    datasets: [{
                        data: [riskSummary.high, riskSummary.medium, riskSummary.low],
                        backgroundColor: ['#dc3545', '#fd7e14', '#198754']
                    }]
                },
                options: {
                    responsive: true,
                    plugins: {
                        legend: {
                            position: 'bottom'
                        }
                    }
                }
            });
        }

        // Tab event listeners
        document.getElementById('maintenance-tab')?.addEventListener('click', function() {
            loadMaintenancePredictions();
        });

        document.getElementById('risks-tab')?.addEventListener('click', function() {
            loadRiskAnalysis();
        });

        document.getElementById('analytics-tab').addEventListener('click', function() {
            loadAnalytics();
        });

        function loadMaintenancePredictions() {
            fetch('ai?action=maintenance-predictions')
            .then(response => response.json())
            .then(data => {
                document.getElementById('maintenanceLoading').style.display = 'none';
                document.getElementById('maintenanceContent').style.display = 'block';
                
                // Update counts
                document.getElementById('urgentCount').textContent = data.prioritySummary.urgent;
                document.getElementById('highCount').textContent = data.prioritySummary.high;
                document.getElementById('mediumCount').textContent = data.prioritySummary.medium;
                document.getElementById('lowCount').textContent = data.prioritySummary.low;
                
                // Populate table
                const tbody = document.getElementById('maintenanceTableBody');
                tbody.innerHTML = '';
                
                data.predictions.forEach(pred => {
                    const row = document.createElement('tr');
                    const priorityClass = pred.priority === 'URGENT' ? 'text-danger' : 
                                        pred.priority === 'HIGH' ? 'text-warning' : 
                                        pred.priority === 'MEDIUM' ? 'text-info' : 'text-success';
                    
                    row.innerHTML = `
                        <td>${pred.equipmentName}</td>
                        <td><span class="badge bg-secondary">${pred.currentStatus}</span></td>
                        <td>${pred.usageHours}h</td>
                        <td>${pred.maintenanceRisk}%</td>
                        <td><span class="fw-bold ${priorityClass}">${pred.priority}</span></td>
                        <td>${pred.daysUntilMaintenance} days</td>
                    `;
                    tbody.appendChild(row);
                });
            })
            .catch(error => {
                console.error('Error loading maintenance predictions:', error);
                document.getElementById('maintenanceLoading').innerHTML = '<div class="alert alert-danger">Error loading maintenance data</div>';
            });
        }

        function loadRiskAnalysis() {
            fetch('ai?action=student-risk-analysis')
            .then(response => response.json())
            .then(data => {
                document.getElementById('risksLoading').style.display = 'none';
                document.getElementById('risksContent').style.display = 'block';
                
                document.getElementById('riskSummaryText').textContent = 
                    `Found ${data.studentsAtRisk} students requiring intervention out of ${data.riskAnalysis.length} analyzed.`;
                
                const container = document.getElementById('riskAnalysisList');
                container.innerHTML = '';
                
                data.riskAnalysis.forEach(analysis => {
                    const card = document.createElement('div');
                    card.className = 'prediction-item p-3 mb-3 rounded';
                    
                    const riskFactorsBadges = analysis.riskFactors.map(factor => 
                        `<span class="badge bg-warning me-1">${factor}</span>`
                    ).join('');
                    
                    const recommendationsList = analysis.recommendations.map(rec => 
                        `<li>${rec}</li>`
                    ).join('');
                    
                    card.innerHTML = `
                        <div class="d-flex justify-content-between align-items-start">
                            <div>
                                <h6 class="mb-1">${analysis.studentName}</h6>
                                <small class="text-muted">${analysis.department} | Attendance: ${analysis.attendanceRate}% | Avg Marks: ${analysis.avgMarks}</small>
                            </div>
                            <span class="badge ${analysis.overallRisk === 'HIGH' ? 'bg-danger' : 'bg-warning'}">${analysis.overallRisk} RISK</span>
                        </div>
                        <div class="mt-2">
                            <strong>Risk Factors:</strong> ${riskFactorsBadges}
                        </div>
                        <div class="mt-2">
                            <strong>Recommendations:</strong>
                            <ul class="mb-0 mt-1">${recommendationsList}</ul>
                        </div>
                    `;
                    
                    container.appendChild(card);
                });
            })
            .catch(error => {
                console.error('Error loading risk analysis:', error);
                document.getElementById('risksLoading').innerHTML = '<div class="alert alert-danger">Error loading risk analysis</div>';
            });
        }

        function loadAnalytics() {
            fetch('ai?action=analytics-dashboard')
            .then(response => response.json())
            .then(data => {
                // Update statistics
                document.getElementById('totalStudentsCount').textContent = data.totalStudents;
                document.getElementById('totalEquipmentCount').textContent = data.totalEquipment || 0;
                document.getElementById('workingEquipmentCount').textContent = data.workingEquipment || 0;
                document.getElementById('utilizationRate').textContent = (data.equipmentUtilization || 0).toFixed(1) + '%';
                
                // Create trend chart
                createTrendChart(data.performanceTrend);
                
                // Create department chart
                createDepartmentChart(data.departmentStats);
            })
            .catch(error => {
                console.error('Error loading analytics:', error);
            });
        }

        function createTrendChart(trendData) {
            const ctx = document.getElementById('trendChart');
            new Chart(ctx, {
                type: 'line',
                data: {
                    labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
                    datasets: [{
                        label: 'Performance Trend',
                        data: trendData,
                        borderColor: '#667eea',
                        backgroundColor: 'rgba(102, 126, 234, 0.1)',
                        tension: 0.4,
                        fill: true
                    }]
                },
                options: {
                    responsive: true,
                    scales: {
                        y: {
                            beginAtZero: true,
                            max: 100
                        }
                    }
                }
            });
        }

        function createDepartmentChart(departmentStats) {
            const ctx = document.getElementById('departmentChart');
            const labels = Object.keys(departmentStats);
            const data = Object.values(departmentStats);
            
            new Chart(ctx, {
                type: 'bar',
                data: {
                    labels: labels,
                    datasets: [{
                        label: 'Students',
                        data: data,
                        backgroundColor: 'rgba(102, 126, 234, 0.8)',
                        borderColor: '#667eea',
                        borderWidth: 1
                    }]
                },
                options: {
                    responsive: true,
                    scales: {
                        y: {
                            beginAtZero: true
                        }
                    }
                }
            });
        }
    </script>
</body>
</html>