#!/usr/bin/env python3
"""Read-only production build preflight; never sends tokens or private data."""
import json, os, sys
from urllib.parse import urlsplit
from urllib.request import urlopen
base=os.environ.get('SAATHI_BACKEND_URL','').rstrip('/')
u=urlsplit(base)
if u.scheme!='https' or not u.hostname or u.username or u.password or u.query or u.fragment or u.path:
 sys.exit('Set SAATHI_BACKEND_URL to the verified HTTPS API origin before building.')
try:
 with urlopen(base+'/health',timeout=20) as r:health=json.load(r)
 with urlopen(base+'/api/public-config',timeout=20) as r:config=json.load(r)
except Exception:
 sys.exit('The configured backend could not be verified. No release was built.')
if health.get('service')!='saathi-api' or health.get('version')!=1:
 sys.exit('The configured host is not the hardened Saathi API.')
if config.get('version')!='2026-12-12' or config.get('privacyApproved') is not True or config.get('firebase',{}).get('projectId')!='saathi-9c122':
 sys.exit('The backend/privacy configuration is not approved for this release.')
if os.environ.get('SAATHI_LIVE_SECURITY_VERIFIED')!='true':
 sys.exit('Run the staging/live synthetic security and deletion checks before setting SAATHI_LIVE_SECURITY_VERIFIED=true.')
print('Backend identity and reviewed public privacy configuration verified.')
