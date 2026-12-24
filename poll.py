import json,time,urllib.request
T=open('/home/sandbox/.vault/github-token-kids-app-repo-2-12f049/password').read().strip()
SHA='d39019d86365d5a4973dc6eb573eb7c299578cae'
def g(u):
    r=urllib.request.Request(u); r.add_header('Authorization',f'Bearer {T}'); r.add_header('Accept','application/vnd.github+json')
    return json.loads(urllib.request.urlopen(r,timeout=30).read().decode())
for i in range(34):
    d=g(f'https://api.github.com/repos/afehe2121/kids-app/actions/runs?head_sha={SHA}&per_page=5')
    runs=d.get('workflow_runs',[])
    if runs:
        r=runs[0]
        print(i, r['id'], r['status'], r['conclusion'], r['html_url'], flush=True)
        if r['status']=='completed':
            if r['conclusion']!='success':
                jobs=g(f"https://api.github.com/repos/afehe2121/kids-app/actions/runs/{r['id']}/jobs")
                for j in jobs.get('jobs',[]):
                    print('JOB',j['name'],j['conclusion'])
                    for s in j.get('steps',[]): print('  STEP',s['name'],s['conclusion'])
            break
    else:
        print(i,'no run yet',flush=True)
    time.sleep(8)
