#!/usr/bin/env bash
# Localhost Setup Verification Script
# Run this to verify everything is set up correctly

echo ""
echo "╔════════════════════════════════════════════════════════════╗"
echo "║   Flutter Attendance System - Localhost Setup Checker      ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Counters
PASSED=0
FAILED=0

# Function to check file exists
check_file() {
    if [ -f "$1" ]; then
        echo -e "${GREEN}✅${NC} $2"
        ((PASSED++))
    else
        echo -e "${RED}❌${NC} $2 (file not found: $1)"
        ((FAILED++))
    fi
}

# Function to check configuration
check_config() {
    if grep -q "$2" "$1"; then
        echo -e "${GREEN}✅${NC} $3"
        ((PASSED++))
    else
        echo -e "${RED}❌${NC} $3"
        ((FAILED++))
    fi
}

echo "📂 Checking File Structure..."
echo "────────────────────────────────────────"

# Check modified files
check_file "lib/config/app_config.dart" "Configuration file exists"
check_file "lib/services/auth_service.dart" "Auth service exists"
check_file "lib/services/api_service.dart" "API service exists"
check_file "lib/screens/verify_code_screen.dart" "Verify code screen exists"
check_file "lib/screens/reset_password_screen.dart" "Reset password screen exists"

echo ""
echo "🔧 Checking Configuration..."
echo "────────────────────────────────────────"

# Check AppConfig settings
check_config "lib/config/app_config.dart" "defaultValue: 'development'" "Default environment set to development"
check_config "lib/config/app_config.dart" "http://localhost:3000" "Development backend URL configured"

echo ""
echo "📜 Checking Documentation..."
echo "────────────────────────────────────────"

# Check documentation files
check_file "README_LOCALHOST.md" "README_LOCALHOST.md exists"
check_file "QUICK_START_LOCALHOST.md" "QUICK_START_LOCALHOST.md exists"
check_file "LOCALHOST_SETUP.md" "LOCALHOST_SETUP.md exists"
check_file "SETUP_LOCALHOST_COMPLETE.md" "SETUP_LOCALHOST_COMPLETE.md exists"
check_file "EMAIL_VERIFICATION_FIX.md" "EMAIL_VERIFICATION_FIX.md exists"
check_file "CHANGES_SUMMARY.md" "CHANGES_SUMMARY.md exists"
check_file "ARCHITECTURE_DIAGRAMS.md" "ARCHITECTURE_DIAGRAMS.md exists"
check_file "DOCUMENTATION_INDEX.md" "DOCUMENTATION_INDEX.md exists"
check_file "START_HERE_LOCALHOST.md" "START_HERE_LOCALHOST.md exists"

echo ""
echo "🚀 Checking Launcher Scripts..."
echo "────────────────────────────────────────"

# Check launcher scripts
check_file "run-dev.bat" "run-dev.bat launcher (Windows)"
check_file "run-dev.sh" "run-dev.sh launcher (Mac/Linux)"

echo ""
echo "🔍 Checking Code Changes..."
echo "────────────────────────────────────────"

# Check for new methods
check_config "lib/services/auth_service.dart" "sendVerificationCode" "sendVerificationCode method added"
check_config "lib/services/auth_service.dart" "resendVerificationCode" "resendVerificationCode method added"
check_config "lib/services/auth_service.dart" "resetPassword" "resetPassword method added"

echo ""
echo "════════════════════════════════════════"
echo "📊 Summary"
echo "════════════════════════════════════════"
echo -e "${GREEN}✅ Passed: $PASSED${NC}"
if [ $FAILED -gt 0 ]; then
    echo -e "${RED}❌ Failed: $FAILED${NC}"
else
    echo -e "${GREEN}❌ Failed: 0${NC}"
fi
echo ""

if [ $FAILED -eq 0 ]; then
    echo "╔════════════════════════════════════════════════════════════╗"
    echo "║           ✅ ALL CHECKS PASSED! READY TO GO!               ║"
    echo "╚════════════════════════════════════════════════════════════╝"
    echo ""
    echo "Next steps:"
    echo "  1. Start your backend: npm start"
    echo "  2. Run the app: run-dev.bat chrome (or run-dev.sh)"
    echo "  3. Test registration + email verification"
    echo "  4. Test password reset flow"
    echo ""
    echo "Documentation: Read README_LOCALHOST.md"
    echo ""
else
    echo "╔════════════════════════════════════════════════════════════╗"
    echo "║          ⚠️  Some checks failed. Please review above.       ║"
    echo "╚════════════════════════════════════════════════════════════╝"
    echo ""
fi
