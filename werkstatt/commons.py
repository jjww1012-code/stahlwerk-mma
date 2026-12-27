import json,sys,urllib.request,urllib.parse
def q(**k):
    k.update(format="json",action="query"); u="https://commons.wikimedia.org/w/api.php?"+urllib.parse.urlencode(k)
    return json.load(urllib.request.urlopen(urllib.request.Request(u,headers={"User-Agent":"photo-reference-lookup/1.0"}),timeout=30))
if __name__=="__main__":
    for c in sys.argv[1:]:
        r=q(list="search",srsearch=c,srnamespace=6,srlimit=12)["query"]["search"]
        print("##",c,len(r)); [print("  ",x["title"][5:95]) for x in r]
