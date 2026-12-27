import json,urllib.request,time,os
tok=open('/home/sandbox/.vault/github-token-kids-app-repo-2-12f049/password').read().strip()
H={'Authorization':'Bearer '+tok,'Accept':'application/vnd.github+json'}
sha='d0338b50301bdbb189735e5c54769cda37b325b8'
for i in range(24):
    r=urllib.request.Request('https://api.github.com/repos/afehe2121/kids-app/actions/runs?per_page=5',headers=H)
    d=json.load(urllib.request.urlopen(r))
    run=[x for x in d['workflow_runs'] if x['head_sha']==sha]
    if run:
        x=run[0]
        print(i,x['id'],x['status'],x['conclusion'],flush=True)
        if x['status']=='completed': break
    else: print(i,'no run yet',flush=True)
    time.sleep(5)
