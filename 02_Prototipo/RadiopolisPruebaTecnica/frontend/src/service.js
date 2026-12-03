import {initial} from './data.js';
const key='radiopolis-demo-v1';
export function load(){try{return JSON.parse(localStorage.getItem(key))||initial();}catch{return initial();}}
export function save(state){localStorage.setItem(key,JSON.stringify(state));}
export function reset(){localStorage.removeItem(key);return initial();}
