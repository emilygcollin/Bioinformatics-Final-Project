
import pandas as pd

infile = "SAMPLENAME_gene_calls.txt"     # <-- change to your file name
outfile = "SAMPLENAME_COG_summary.txt"  # <-- change to the output name you want

df = pd.read_csv(infile, sep="\t", usecols=["gene_callers_id", "COG24_CATEGORY"])

# keep only the first hit (before the first "!!!"); blank = uncharacterized
df["category"] = df["COG24_CATEGORY"].fillna("").str.split("!!!").str[0]
df["category"] = df["category"].replace("", "Uncharacterized")

counts = df.drop_duplicates("gene_callers_id")["category"].value_counts()
counts.to_csv(outfile, sep="\t", header=["gene_count"], index_label="COG_category")

print(counts)
