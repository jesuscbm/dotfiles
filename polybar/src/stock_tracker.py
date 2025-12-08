#!/usr/bin/env python3

"""
Script to display in Polybar-friendly way information of given stocks. Useful to see yout positions crash in live.

Usage: stock_tracker.py --tickers <ticker1> <ticker2> ..

Created by: Jesús Blázquez
Inspired in: Polystock by Zachary Ashen. His is great I just don't like yahoo_fin
"""

import argparse
import yfinance as yf

import yfinance as yf

def printTicker(ticker: str):
    stock = yf.Ticker(ticker)
    
    info = stock.info
    price = info.get('regularMarketPrice')
    prev_close = info.get('previousClose')

    if price is None or prev_close is None:
        return
        
    # Evitar división por cero
    if prev_close == 0:
        print(f"%{{F#7dcfff}} {ticker}: (NaN) %{{F-}}", end=" ")
        return

    percent = ((price - prev_close) / prev_close) * 100

    # Colors are my palette's. Icons are Material Design Icon's
    if percent > 0:
        print(f"%{{F#9ece6a}} {ticker}: {percent:.2f}% %{{F-}}", end="")
    elif percent < 0:
        print(f"%{{F#F7768E}} {ticker}: {percent:.2f}% %{{F-}}", end=" ")
    else:
        print(f"%{{F#7dcfff}} {ticker}: {percent:.2f}% %{{F-}}", end=" ")


parser = argparse.ArgumentParser()
parser.add_argument("--tickers", help="Tickers to display", type=str, nargs="+")
args = parser.parse_args()

if args.tickers is None:
    print("No tickers provided")
    exit(1)

tickers = args.tickers

# data = yf.download(tickers, period="1d", interval="1d", progress=False, auto_adjust=False)
# if data is None or data.empty:
#     print(f"%{{F#7dcfff}}%{{F-}}")
#     exit(1)

# print(data)

for ticker in tickers:
    try:
        printTicker(ticker)
    except Exception as e:
        print(e)
        print(f"%{{F#7dcfff}}%{{F-}}")
        exit(1)
