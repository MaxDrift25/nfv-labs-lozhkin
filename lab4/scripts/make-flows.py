import os,json,pathlib
s=os.environ['STUDENT']; n=int(os.environ['N']); d=pathlib.Path('flows'); d.mkdir(exist_ok=True)
def flow(name,sw,port,out,extra=None,priority=200):
    m={'in-port':f'openflow:{sw}:{port}'}; m.update(extra or {})
    a={'drop-action':{}} if out is None else {'output-action':{'output-node-connector':str(out)}}
    f={'flow-node-inventory:flow':[{'id':s+'-'+name,'table_id':0,'priority':priority,'match':m,'instructions':{'instruction':[{'order':0,'apply-actions':{'action':[{'order':0,**a}]}}]}}]}
    (d/(name+'.json')).write_text(json.dumps(f,indent=2)+'\n')
flow('s1-1to2',1,1,2); flow('s1-2to1',1,2,1)
for h,p in [(2,1),(3,3)]:
    ip=f'10.{n}.4.{h}/32'
    flow(f's2-to-h{h}-ip',2,2,p,{'ethernet-match':{'ethernet-type':{'type':2048}},'ipv4-destination':ip})
    flow(f's2-to-h{h}-arp',2,2,p,{'ethernet-match':{'ethernet-type':{'type':2054}},'arp-target-transport-address':ip})
flow('s2-1to2',2,1,2); flow('s2-3to2',2,3,2)
flow('acl-icmp-h3',1,1,None,{'ethernet-match':{'ethernet-type':{'type':2048}},'ip-match':{'ip-protocol':1},'ipv4-destination':f'10.{n}.4.3/32'},500+n)
