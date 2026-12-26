#!/usr/bin/env python3
"""Peuplement fictif local par défaut. Aucun secret dans ce script."""
import argparse,json,os,urllib.request,urllib.error,urllib.parse
p=argparse.ArgumentParser();p.add_argument('--project',default='demo-idara-rdv');p.add_argument('--host',default='127.0.0.1:8080');p.add_argument('--production',action='store_true');args=p.parse_args()
if args.production:
 token=os.environ.get('FIREBASE_SEED_TOKEN')
 if not token:raise SystemExit('FIREBASE_SEED_TOKEN requis (jeton OAuth éphémère, jamais versionné).')
 base='https://firestore.googleapis.com'
else:
 if args.host.split(':')[0] not in ['localhost','127.0.0.1']:raise SystemExit('Le peuplement local exige localhost.')
 base='http://'+args.host;token='owner'
def value(v):
 if v is None:return {'nullValue':None}
 if isinstance(v,bool):return {'booleanValue':v}
 if isinstance(v,int):return {'integerValue':str(v)}
 if isinstance(v,list):return {'arrayValue':{'values':[value(x) for x in v]}}
 return {'stringValue':str(v)}
count=0
for collection,documents in json.load(open('firebase/seed.json',encoding='utf-8')).items():
 for uid,data in documents.items():
  url=f'{base}/v1/projects/{args.project}/databases/(default)/documents/{collection}/{urllib.parse.quote(uid,safe="")}?currentDocument.exists=false'
  req=urllib.request.Request(url,data=json.dumps({'fields':{k:value(v) for k,v in data.items()}}).encode(),headers={'Content-Type':'application/json','Authorization':'Bearer '+token},method='PATCH')
  try:urllib.request.urlopen(req,timeout=15).read();count+=1
  except urllib.error.HTTPError as e:
   if e.code not in [409,412]:raise
print(f'{count} documents fictifs ajoutés ; documents existants préservés.')
