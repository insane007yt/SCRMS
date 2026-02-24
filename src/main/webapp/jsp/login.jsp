<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>SCRMS - Smart Campus Resource Management</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css" rel="stylesheet">
    <link href="css/modern.css" rel="stylesheet">
    <style>
        .brand-badge { background: linear-gradient(135deg,#2563eb,#16a34a); border-radius: 1rem; width: 64px; height: 64px; display:flex; align-items:center; justify-content:center; }
        .feature-card { background: rgba(255,255,255,0.8); border:1px solid rgba(37,99,235,0.15); border-radius: .75rem; }
        .tab-pill .nav-link { border-radius: 9999px; }
        .error-message { display:none; }
    </style>
</head>
<body>
<div class="min-vh-100 d-flex align-items-center justify-content-center" style="background: linear-gradient(135deg,#eff6ff,#ecfdf5,#e0f2fe);">
  <div class="container">
    <div class="row g-4 align-items-center justify-content-center">
      <div class="col-lg-6">
        <div class="text-center text-md-start">
          <div class="d-flex align-items-center justify-content-center justify-content-md-start gap-3 mb-3">
            <div class="brand-badge"><i class="bi bi-mortarboard-fill text-white fs-3"></i></div>
            <div>
              <h3 class="mb-0 text-primary">Smart College</h3>
              <p class="mb-0 text-success">Resource Management System</p>
            </div>
          </div>
          <h4 class="text-primary">Welcome to SCRMS</h4>
          <p class="text-muted">An intelligent platform for managing academic resources, tracking performance, and promoting sustainable campus operations.</p>
          <div class="row g-3 pt-2">
            <div class="col-12">
              <div class="feature-card p-3 d-flex align-items-center gap-3">
                <div class="bg-primary-subtle p-3 rounded"><i class="bi bi-graph-up text-primary"></i></div>
                <div>
                  <div class="fw-semibold text-primary">AI-Powered Predictions</div>
                  <small class="text-muted">Smart analytics for academic success</small>
                </div>
              </div>
            </div>
            <div class="col-12">
              <div class="feature-card p-3 d-flex align-items-center gap-3">
                <div class="bg-success-subtle p-3 rounded"><i class="bi bi-leaf text-success"></i></div>
                <div>
                  <div class="fw-semibold text-success">Sustainability First</div>
                  <small class="text-muted">Track energy & optimize resources</small>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
      <div class="col-lg-5">
        <div class="card shadow border-0">
          <div class="card-header bg-white border-0 pb-0">
            <h5 class="mb-0">Sign In</h5>
            <small class="text-muted">Choose your role and enter credentials</small>
          </div>
          <div class="card-body">
            <ul class="nav nav-pills nav-fill mb-3" id="roleTabs" role="tablist">
              <li class="nav-item" role="presentation"><button class="nav-link active" id="tab-student" data-bs-toggle="tab" data-bs-target="#pane-student" type="button" role="tab">Student</button></li>
              <li class="nav-item" role="presentation"><button class="nav-link" id="tab-faculty" data-bs-toggle="tab" data-bs-target="#pane-faculty" type="button" role="tab">Faculty</button></li>
              <li class="nav-item" role="presentation"><button class="nav-link" id="tab-admin" data-bs-toggle="tab" data-bs-target="#pane-admin" type="button" role="tab">Admin</button></li>
            </ul>

            <div class="error-message alert alert-danger" id="errorMessage"><span id="errorText">Invalid credentials</span></div>

            <div class="tab-content">
              <div class="tab-pane fade show active" id="pane-student" role="tabpanel">
                <form action="${pageContext.request.contextPath}/login" method="post" class="vstack gap-3">
                  <input type="hidden" name="role" value="STUDENT" />
                  <div>
                    <label class="form-label">Email or Reg No</label>
                    <input type="text" class="form-control" name="username" required />
                  </div>
                  <div>
                    <label class="form-label">Password</label>
                    <input type="password" class="form-control" name="password" required />
                  </div>
                  <div class="d-grid gap-2">
                    <button class="btn btn-primary" type="submit">Sign In as Student</button>
                    <button type="button" class="btn btn-outline-secondary" onclick="quickDemo('STUDENT', this.form)"><i class="bi bi-lightning-charge me-2"></i>Quick Demo Login</button>
                  </div>
                </form>
              </div>
              <div class="tab-pane fade" id="pane-faculty" role="tabpanel">
                <form action="${pageContext.request.contextPath}/login" method="post" class="vstack gap-3">
                  <input type="hidden" name="role" value="FACULTY" />
                  <div>
                    <label class="form-label">Email</label>
                    <input type="text" class="form-control" name="username" required />
                  </div>
                  <div>
                    <label class="form-label">Password</label>
                    <input type="password" class="form-control" name="password" required />
                  </div>
                  <div class="d-grid gap-2">
                    <button class="btn btn-primary" type="submit">Sign In as Faculty</button>
                    <button type="button" class="btn btn-outline-secondary" onclick="quickDemo('FACULTY', this.form)"><i class="bi bi-lightning-charge me-2"></i>Quick Demo Login</button>
                  </div>
                </form>
              </div>
              <div class="tab-pane fade" id="pane-admin" role="tabpanel">
                <form action="${pageContext.request.contextPath}/login" method="post" class="vstack gap-3">
                  <input type="hidden" name="role" value="ADMIN" />
                  <div>
                    <label class="form-label">Email</label>
                    <input type="text" class="form-control" name="username" required />
                  </div>
                  <div>
                    <label class="form-label">Password</label>
                    <input type="password" class="form-control" name="password" required />
                  </div>
                  <div class="d-grid gap-2">
                    <button class="btn btn-primary" type="submit">Sign In as Admin</button>
                    <button type="button" class="btn btn-outline-secondary" onclick="quickDemo('ADMIN', this.form)"><i class="bi bi-lightning-charge me-2"></i>Quick Demo Login</button>
                  </div>
                </form>
              </div>
            </div>
            <div class="text-center mt-3">
              <small>Don’t have an account? <a href="${pageContext.request.contextPath}/signup">Sign up</a></small>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</div>

<script>
function quickDemo(role, form){
  // ensure role matches selected demo
  const roleInput = form.querySelector('input[name="role"]');
  if (roleInput) roleInput.value = role;
  // add demo flag
  let demo = form.querySelector('input[name="demo"]');
  if (!demo) { demo = document.createElement('input'); demo.type='hidden'; demo.name='demo'; form.appendChild(demo); }
  demo.value = 'true';
  // populate safe defaults to avoid any required or null issues
  const user = form.querySelector('input[name="username"]'); if (user) user.value = (role + "_DEMO");
  const pwd = form.querySelector('input[name="password"]'); if (pwd) pwd.value = 'demo';
  // submit
  form.submit();
}
document.addEventListener('DOMContentLoaded', function(){
  const params = new URLSearchParams(location.search);
  const err = params.get('error');
  if (err){
    const box = document.getElementById('errorMessage');
    const text = document.getElementById('errorText');
    box.style.display='block';
    text.textContent = err==='auth' ? 'Invalid username or password' : (err==='role' ? 'Invalid user role' : 'Login error');
  }
});
</script>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
